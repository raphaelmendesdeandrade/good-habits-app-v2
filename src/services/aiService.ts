import { Activity } from "../types";

export interface AIUpdate {
  activityId: string;
  activityTitle: string;
  completed: boolean;
  duration?: number;
  note?: string;
  day?: string;
  isNew?: boolean;
  suggestedCategoryName?: string;
  suggestedCategoryIcon?: string;
}

export async function processDictation(transcript: string, activities: Activity[], customPrompt?: string): Promise<AIUpdate[]> {
  try {
    const response = await fetch("/api/ai/process-dictation", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ transcript, activities, customPrompt })
    });

    if (!response.ok) {
      throw new Error("AI request failed");
    }

    return await response.json();
  } catch (error) {
    console.error("Failed to process dictation via server", error);
    return [];
  }
}
