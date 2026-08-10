import "server-only";

import { Resend } from "resend";

export async function addNewsletterContact(email: string) {
  const apiKey = process.env.RESEND_API_KEY;

  if (!apiKey) {
    return { configured: false, error: null };
  }

  const segmentId = process.env.RESEND_NEWSLETTER_SEGMENT_ID;
  const topicId = process.env.RESEND_NEWSLETTER_TOPIC_ID;
  const resend = new Resend(apiKey);

  const { error } = await resend.contacts.create({
    email,
    unsubscribed: false,
    segments: segmentId ? [{ id: segmentId }] : undefined,
    topics: topicId ? [{ id: topicId, subscription: "opt_in" }] : undefined,
  });

  if (error) {
    const existing = await resend.contacts.get({ email });

    if (!existing.data) {
      return { configured: true, error };
    }

    const [segmentResult, topicResult] = await Promise.all([
      segmentId
        ? resend.contacts.segments.add({ email, segmentId })
        : Promise.resolve({ error: null }),
      topicId
        ? resend.contacts.topics.update({
            email,
            topics: [{ id: topicId, subscription: "opt_in" }],
          })
        : Promise.resolve({ error: null }),
    ]);

    const segmentError =
      segmentResult.error && !/already/i.test(segmentResult.error.message)
        ? segmentResult.error
        : null;
    const syncError = segmentError ?? topicResult.error;
    return { configured: true, error: syncError };
  }

  return { configured: true, error: null };
}

export async function getNewsletterContacts() {
  const apiKey = process.env.RESEND_API_KEY;
  const segmentId = process.env.RESEND_NEWSLETTER_SEGMENT_ID;

  if (!apiKey || !segmentId) {
    return { configured: false, contacts: [] };
  }

  const resend = new Resend(apiKey);
  const { data, error } = await resend.contacts.list({
    segmentId,
    limit: 100,
  });

  if (error) {
    console.error("[newsletter] Could not load Resend contacts", {
      name: error.name,
      message: error.message,
    });
    return { configured: true, contacts: [] };
  }

  return {
    configured: true,
    contacts: data?.data ?? [],
  };
}
