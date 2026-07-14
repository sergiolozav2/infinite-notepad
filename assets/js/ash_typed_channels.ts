import type { NotepadChannel, NotepadChannelEvents, NotepadChannelHandlers, NotepadChannelRefs } from "./ash_types";
export type * from "./ash_types";

export function createNotepadChannel(
  socket: { channel(topic: string, params?: object): unknown }
): NotepadChannel {
  return socket.channel("notepad") as NotepadChannel;
}

export function onNotepadChannelMessage<E extends keyof NotepadChannelEvents>(
  channel: NotepadChannel,
  event: E,
  handler: (payload: NotepadChannelEvents[E]) => void
): number {
  return channel.on(event, (payload: unknown) => handler(payload as NotepadChannelEvents[E]));
}

export function onNotepadChannelMessages(
  channel: NotepadChannel,
  handlers: NotepadChannelHandlers
): NotepadChannelRefs {
  const refs: NotepadChannelRefs = {};
  for (const event in handlers) {
    const e = event as keyof NotepadChannelEvents;
    const handler = handlers[e];
    if (handler) {
      refs[e] = channel.on(event, (payload) => (handler as (p: unknown) => void)(payload));
    }
  }
  return refs;
}

export function unsubscribeNotepadChannel(
  channel: NotepadChannel,
  refs: NotepadChannelRefs
): void {
  for (const event in refs) {
    const e = event as keyof NotepadChannelRefs;
    const ref = refs[e];
    if (ref !== undefined) {
      channel.off(event, ref);
    }
  }
}