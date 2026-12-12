// The texts and the FCM message of a server push, in the phone's language.
// Kept apart from index.ts (no network, no secrets) so it is easy to read
// and check.

export type Language = "en" | "fr" | "ar";

const memberJoined: Record<
  Language,
  (name: string, household: string) => { title: string; body: string }
> = {
  en: (name, household) => ({
    title: `New member in ${household}`,
    body: `${name} joined with your invite code.`,
  }),
  fr: (name, household) => ({
    title: `Nouveau membre dans ${household}`,
    body: `${name} a rejoint le foyer avec votre code d’invitation.`,
  }),
  ar: (name, household) => ({
    title: `فرد جديد في ${household}`,
    body: `انضم ${name} إلى المنزل برمز الدعوة.`,
  }),
};

/** The language saved with a token, or English for anything else. */
export function languageOf(value: unknown): Language {
  return value === "fr" || value === "ar" ? value : "en";
}

/**
 * The FCM HTTP v1 message telling [token]'s phone that [name] joined
 * [household]. The app reads `data.type` (PushData in
 * lib/core/services/notification_service.dart): "member_joined" refreshes
 * the household, and a tap opens the Family tab.
 */
export function memberJoinedMessage(args: {
  token: string;
  language: Language;
  name: string;
  household: string;
  householdId: string;
}) {
  const text = memberJoined[args.language](args.name, args.household);
  return {
    message: {
      token: args.token,
      notification: text,
      data: { type: "member_joined", household_id: args.householdId },
      android: {
        priority: "high",
        notification: {
          // The app's channel and icon (FirebaseNotificationService).
          channel_id: "darna_reminders",
          icon: "ic_notification",
          color: "#0F4D46",
        },
      },
    },
  };
}
