import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";

const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

interface APNsPayload {
  aps: {
    alert: { title: string; body: string };
    sound: string;
    badge?: number;
  };
}

async function sendAPNs(deviceToken: string, payload: APNsPayload) {
  const teamId = Deno.env.get("APPLE_TEAM_ID")!;
  const keyId = Deno.env.get("APNS_KEY_ID")!;
  const bundleId = "no.abbos.app";

  // In production, sign JWT with APNs auth key and POST to api.push.apple.com
  // This is a placeholder for the APNs HTTP/2 call
  console.log(`[APNs] Sending to ${deviceToken}: ${JSON.stringify(payload)}`);
}

serve(async (req) => {
  const supabase = createClient(supabaseUrl, supabaseServiceKey);
  const now = new Date();
  const results = { upcoming: 0, weekly: 0, trials: 0 };

  // 1. Upcoming payment reminders
  const { data: upcoming } = await supabase
    .from("subscriptions")
    .select(
      `
      name, price, currency, next_payment_date, notify_days_before,
      user_id,
      profiles!inner(device_token, notification_preferences)
    `
    )
    .eq("status", "active")
    .not("profiles.device_token", "is", null);

  if (upcoming) {
    for (const sub of upcoming) {
      const paymentDate = new Date(sub.next_payment_date);
      const daysUntil = Math.ceil(
        (paymentDate.getTime() - now.getTime()) / (1000 * 60 * 60 * 24)
      );
      const notifyDays = sub.notify_days_before || 1;

      if (daysUntil === notifyDays) {
        const profile = sub.profiles as any;
        const dayText = notifyDays === 1 ? "i morgen" : `om ${notifyDays} dager`;

        await sendAPNs(profile.device_token, {
          aps: {
            alert: {
              title: "Kommende trekk",
              body: `${sub.name} trekker ${sub.price} ${sub.currency} ${dayText}`,
            },
            sound: "default",
          },
        });
        results.upcoming++;
      }
    }
  }

  // 2. Monday weekly summary
  if (now.getDay() === 1) {
    const weekEnd = new Date(now);
    weekEnd.setDate(weekEnd.getDate() + 7);

    const { data: profiles } = await supabase
      .from("profiles")
      .select("id, device_token, notification_preferences")
      .not("device_token", "is", null);

    if (profiles) {
      for (const profile of profiles) {
        const prefs = profile.notification_preferences as any;
        if (!prefs?.weekly_summary) continue;

        const { data: weekSubs } = await supabase
          .from("subscriptions")
          .select("price")
          .eq("user_id", profile.id)
          .eq("status", "active")
          .gte("next_payment_date", now.toISOString().split("T")[0])
          .lte("next_payment_date", weekEnd.toISOString().split("T")[0]);

        if (weekSubs && weekSubs.length > 0) {
          const total = weekSubs.reduce(
            (sum, s) => sum + Number(s.price),
            0
          );

          await sendAPNs(profile.device_token, {
            aps: {
              alert: {
                title: "Ukentlig oppsummering",
                body: `Denne uken: ${weekSubs.length} trekk, totalt ${total} kr`,
              },
              sound: "default",
            },
          });
          results.weekly++;
        }
      }
    }
  }

  // 3. Trial expiry warnings
  const twoDaysFromNow = new Date(now);
  twoDaysFromNow.setDate(twoDaysFromNow.getDate() + 2);

  const { data: trials } = await supabase
    .from("subscriptions")
    .select(
      `
      name, trial_end_date, user_id,
      profiles!inner(device_token)
    `
    )
    .eq("status", "trial")
    .eq("trial_end_date", twoDaysFromNow.toISOString().split("T")[0])
    .not("profiles.device_token", "is", null);

  if (trials) {
    for (const sub of trials) {
      const profile = sub.profiles as any;
      await sendAPNs(profile.device_token, {
        aps: {
          alert: {
            title: "Proveperiode utloper",
            body: `Proveperioden for ${sub.name} utloper om 2 dager`,
          },
          sound: "default",
        },
      });
      results.trials++;
    }
  }

  return new Response(JSON.stringify({ success: true, sent: results }), {
    headers: { "Content-Type": "application/json" },
  });
});
