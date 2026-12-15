import { createClient } from "npm:@supabase/supabase-js@2";
import { JWT } from "npm:google-auth-library@9";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type, x-webhook-secret",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") return new Response("Méthode non autorisée", { status: 405 });

  const secret = Deno.env.get("WEBHOOK_SECRET");
  if (!secret || req.headers.get("x-webhook-secret") !== secret) {
    return new Response("Interdit", { status: 401 });
  }

  try {
    const payload = await req.json();
    const record = payload?.record;
    if (!record || typeof record !== "object") {
      return Response.json({ error: "Enregistrement de commande absent ou invalide." }, { status: 400 });
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    const serviceAccountRaw = Deno.env.get("FIREBASE_SERVICE_ACCOUNT");
    if (!supabaseUrl || !serviceRoleKey || !serviceAccountRaw) {
      throw new Error("Secrets Supabase/Firebase manquants dans l'environnement de la fonction.");
    }

    const db = createClient(supabaseUrl, serviceRoleKey);
    const { data: admins, error: adminError } = await db.from("admins").select("user_id");
    if (adminError) throw adminError;
    if (!admins?.length) return Response.json({ sent: 0, reason: "Aucun administrateur configuré." });

    const adminIds = admins.map((admin) => admin.user_id);
    const { data: rows, error: tokenError } = await db
      .from("push_tokens")
      .select("token")
      .in("user_id", adminIds);
    if (tokenError) throw tokenError;
    if (!rows?.length) return Response.json({ sent: 0, reason: "Aucun appareil n'a activé les notifications." });

    const account = JSON.parse(serviceAccountRaw);
    const jwt = new JWT({
      email: account.client_email,
      key: account.private_key,
      scopes: ["https://www.googleapis.com/auth/firebase.messaging"],
    });
    const accessToken = await jwt.getAccessToken();
    if (!accessToken.token) throw new Error("Impossible d'obtenir un jeton d'accès Google.");

    const appUrl = (Deno.env.get("APP_URL") ?? "").replace(/\/$/, "");
    const product = record.proposed_model || record.model || "Article";
    const quantity = record.quantity ?? 1;
    const body = `${quantity} × ${product}`;
    const orderId = record.id == null ? "" : String(record.id);
    const notificationTag = `tombdo-order-${orderId || record.created_at || "new"}`;

    const results = await Promise.all(rows.map(async ({ token }) => {
      const response = await fetch(
        `https://fcm.googleapis.com/v1/projects/${account.project_id}/messages:send`,
        {
          method: "POST",
          headers: {
            Authorization: `Bearer ${accessToken.token}`,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            message: {
              token,
              notification: {
                title: "Nouvelle commande Tombdo",
                body,
              },
              data: {
                order_id: orderId,
                type_commande: String(record.type_commande ?? ""),
              },
              android: {
                priority: "high",
                notification: {
                  channel_id: "tombdo_orders",
                  sound: "default",
                  priority: "max",
                  click_action: "FLUTTER_NOTIFICATION_CLICK",
                },
              },
              webpush: {
                headers: { Urgency: "high" },
                notification: {
                  title: "Nouvelle commande Tombdo",
                  body,
                  icon: appUrl ? `${appUrl}/icons/Icon-192.png` : "/icons/Icon-192.png",
                  badge: appUrl ? `${appUrl}/icons/Icon-192.png` : "/icons/Icon-192.png",
                  tag: notificationTag,
                },
                fcm_options: appUrl ? { link: appUrl } : undefined,
              },
            },
          }),
        },
      );
      const responseText = await response.text();
      if (!response.ok) {
        console.error("FCM send failed", response.status, responseText);
        if (responseText.includes("UNREGISTERED") || responseText.includes("registration-token-not-registered")) {
          await db.from("push_tokens").delete().eq("token", token);
        }
      }
      return { status: response.status, ok: response.ok };
    }));

    const sent = results.filter((result) => result.ok).length;
    return Response.json({ sent, total: results.length, results });
  } catch (error) {
    console.error("notify-order error", error);
    return Response.json({ error: error instanceof Error ? error.message : String(error) }, { status: 500 });
  }
});
