import "jsr:@supabase/functions-js/edge-runtime.d.ts";

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

type FeedbackEventType = "created" | "status_updated";

const jsonHeaders = {
  "Content-Type": "application/json",
};

Deno.serve(async (req) => {
  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: "Missing authorization header" }),
        { status: 401, headers: jsonHeaders },
      );
    }

    const { event_type, feedback_id, actor_id } = await req.json() as {
      event_type?: FeedbackEventType;
      feedback_id?: string;
      actor_id?: string;
    };

    if (!event_type || !feedback_id) {
      return new Response(
        JSON.stringify({ error: "event_type and feedback_id are required" }),
        { status: 400, headers: jsonHeaders },
      );
    }

    const supabaseAdmin = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
      {
        global: {
          headers: {
            Authorization: authHeader,
          },
        },
      },
    );

    const { data: feedback, error: feedbackError } = await supabaseAdmin
      .from("feedback_items")
      .select(`
        id,
        title,
        status,
        created_by,
        project:client_projects!feedback_items_project_id_fkey(name),
        creator:users!feedback_items_created_by_fkey(id, name)
      `)
      .eq("id", feedback_id)
      .single();

    if (feedbackError || !feedback) {
      return new Response(
        JSON.stringify({ error: feedbackError?.message ?? "Feedback not found" }),
        { status: 404, headers: jsonHeaders },
      );
    }

    let recipients: string[] = [];
    let title = "";
    let body = "";

    if (event_type === "created") {
      const { data: admins, error: adminsError } = await supabaseAdmin
        .from("users")
        .select("id")
        .eq("role", "admin")
        .eq("is_active", true);

      if (adminsError) {
        return new Response(
          JSON.stringify({ error: adminsError.message }),
          { status: 500, headers: jsonHeaders },
        );
      }

      recipients = (admins ?? [])
        .map((admin) => admin.id as string)
        .where((id) => id != actor_id);
      title = "New feedback submitted";
      body = `${feedback.title} in ${(feedback.project as { name?: string } | null)?.name ?? "a project"}`;
    }

    if (event_type === "status_updated") {
      const creatorId = feedback.created_by as string;
      if (creatorId != actor_id) {
        recipients = [creatorId];
      }
      title = "Feedback status updated";
      body = `${feedback.title} is now ${String(feedback.status).replaceAll("_", " ")}`;
    }

    if (recipients.isEmpty) {
      return new Response(
        JSON.stringify({ ok: true, sent: false, reason: "no_recipients" }),
        { status: 200, headers: jsonHeaders },
      );
    }

    const oneSignalApiKey = Deno.env.get("ONESIGNAL_REST_API_KEY");
    const oneSignalAppId = Deno.env.get("ONESIGNAL_APP_ID") ?? "e28b7aca-f093-4262-9019-3369d29be7dd";

    if (!oneSignalApiKey) {
      return new Response(
        JSON.stringify({ ok: true, sent: false, reason: "missing_onesignal_key" }),
        { status: 200, headers: jsonHeaders },
      );
    }

    const notificationResponse = await fetch("https://api.onesignal.com/notifications?c=push", {
      method: "POST",
      headers: {
        ...jsonHeaders,
        Authorization: `Key ${oneSignalApiKey}`,
      },
      body: JSON.stringify({
        app_id: oneSignalAppId,
        target_channel: "push",
        include_aliases: {
          external_id: recipients,
        },
        headings: {
          en: title,
        },
        contents: {
          en: body,
        },
      }),
    });

    const notificationPayload = await notificationResponse.text();

    return new Response(
      JSON.stringify({
        ok: notificationResponse.ok,
        sent: notificationResponse.ok,
        status: notificationResponse.status,
        recipients,
        response: notificationPayload,
      }),
      {
        status: notificationResponse.ok ? 200 : 502,
        headers: jsonHeaders,
      },
    );
  } catch (error) {
    const message = error instanceof Error ? error.message : String(error);
    return new Response(JSON.stringify({ error: message }), {
      status: 500,
      headers: jsonHeaders,
    });
  }
});