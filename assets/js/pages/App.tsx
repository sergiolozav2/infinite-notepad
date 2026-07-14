import { FormEvent, useEffect, useState } from "react";
import { Channel, Socket } from "phoenix";
import {
  buildCSRFHeaders,
  createWord,
  listWords,
} from "../ash_rpc";
import {
  createNotepadChannel,
  onNotepadChannelMessages,
  unsubscribeNotepadChannel,
} from "../ash_typed_channels";
import type { WordCreatedPayload } from "../ash_types";

interface AppProps {
  user_id: string;
}

const wordFields = [
  "id",
  "text",
  "red",
  "green",
  "blue",
  "userId",
  "createdAt",
] as const;

const colorPalette = [
  { red: 239, green: 68, blue: 68 },
  { red: 59, green: 130, blue: 246 },
  { red: 249, green: 115, blue: 22 },
];

function mergeWords(
  current: WordCreatedPayload[],
  incoming: WordCreatedPayload | WordCreatedPayload[],
) {
  const wordsById = new Map(current.map((word) => [word.id, word]));

  for (const word of Array.isArray(incoming) ? incoming : [incoming]) {
    wordsById.set(word.id, word);
  }

  return Array.from(wordsById.values()).sort((left, right) =>
    String(left.createdAt).localeCompare(String(right.createdAt)),
  );
}

function randomColor() {
  return colorPalette[Math.floor(Math.random() * colorPalette.length)];
}

export default function App({ user_id: userId }: AppProps) {
  const [words, setWords] = useState<WordCreatedPayload[]>([]);
  const [text, setText] = useState("");
  const [loading, setLoading] = useState(true);
  const [publishing, setPublishing] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [connected, setConnected] = useState(false);

  useEffect(() => {
    let active = true;
    const socket = new Socket("/socket", { params: { userId } });
    socket.connect();

    const typedChannel = createNotepadChannel(socket);
    const channel = typedChannel as unknown as Channel;
    const refs = onNotepadChannelMessages(typedChannel, {
      word_created: (word) => {
        if (active) setWords((current) => mergeWords(current, word));
      },
    });

    channel
      .join()
      .receive("ok", () => active && setConnected(true))
      .receive("error", () => active && setConnected(false));

    async function loadWords() {
      try {
        const result = await listWords({
          fields: [...wordFields],
          headers: buildCSRFHeaders(),
        });

        if (!active) return;

        if (result.success) {
          setWords((current) =>
            mergeWords(current, result.data as WordCreatedPayload[]),
          );
        } else {
          setError(result.errors[0]?.shortMessage ?? "Could not load the notepad.");
        }
      } catch {
        if (active) setError("Could not load the notepad.");
      } finally {
        if (active) setLoading(false);
      }
    }

    void loadWords();

    return () => {
      active = false;
      unsubscribeNotepadChannel(typedChannel, refs);
      channel.leave();
      socket.disconnect();
    };
  }, [userId]);

  async function publish(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const value = text.trim();
    if (!value || publishing) return;

    setPublishing(true);
    setError(null);

    try {
      const color = randomColor();
      const result = await createWord({
        input: { text: value, ...color, userId },
        fields: [...wordFields],
        headers: buildCSRFHeaders(),
      });

      if (result.success) {
        setWords((current) =>
          mergeWords(current, result.data as WordCreatedPayload),
        );
        setText("");
      } else {
        setError(result.errors[0]?.shortMessage ?? "Could not publish your words.");
      }
    } catch {
      setError("Could not publish your words.");
    } finally {
      setPublishing(false);
    }
  }

  return (
    <main id="global-notepad" className="min-h-screen bg-[#fdfcf9] text-stone-900">
      <div className="mx-auto w-full max-w-3xl px-5 pb-24 pt-8 sm:px-8 sm:pt-12">
        <form
          id="word-form"
          onSubmit={publish}
          className="group flex items-center gap-3 border-b border-stone-300 pb-3 transition-colors focus-within:border-stone-700"
        >
          <span
            className={[
              "size-2 shrink-0 rounded-full transition-colors duration-300",
              connected ? "bg-emerald-500" : "bg-stone-300",
            ].join(" ")}
            aria-label={connected ? "Live updates connected" : "Connecting to live updates"}
            title={connected ? "Live" : "Connecting"}
          />
          <input
            id="word-input"
            type="text"
            value={text}
            onChange={(event) => setText(event.target.value)}
            placeholder="Write something to the world…"
            autoComplete="off"
            autoFocus
            className="min-w-0 flex-1 bg-transparent py-2 text-base leading-7 text-stone-900 outline-none placeholder:text-stone-400 sm:text-lg"
          />
          <button
            id="publish-button"
            type="submit"
            disabled={!text.trim() || publishing}
            className="rounded-full bg-stone-900 px-4 py-2 text-sm font-medium text-white transition duration-200 hover:-translate-y-0.5 hover:bg-stone-700 disabled:translate-y-0 disabled:cursor-not-allowed disabled:bg-stone-300"
          >
            {publishing ? "Publishing…" : "Publish"}
          </button>
        </form>

        {error && (
          <p id="notepad-error" role="alert" className="mt-3 text-sm text-red-700">
            {error}
          </p>
        )}

        <section
          id="word-stream"
          aria-live="polite"
          aria-busy={loading}
          className="mt-10 text-left"
        >
          <p className="text-[1.05rem] leading-8 tracking-[-0.01em] sm:text-lg">
            {words.map((word) => (
              <span
                key={word.id}
                className="box-decoration-clone mr-1 rounded-sm px-0.5 py-0.5 transition-colors duration-300"
                style={{
                  backgroundColor: `rgba(${word.red}, ${word.green}, ${word.blue}, 0.16)`,
                }}
              >
                {word.text}{" "}
              </span>
            ))}
          </p>
        </section>
      </div>
    </main>
  );
}
