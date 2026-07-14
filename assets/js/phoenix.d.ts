declare module "phoenix" {
  export class Push {
    receive(
      status: "ok" | "error" | "timeout",
      callback: (response: unknown) => void,
    ): Push;
  }

  export class Channel {
    join(timeout?: number): Push;
    leave(timeout?: number): Push;
    on(event: string, callback: (payload: unknown) => void): number;
    off(event: string, ref?: number): void;
  }

  export class Socket {
    constructor(endpoint: string, options?: Record<string, unknown>);
    connect(params?: Record<string, unknown>): void;
    disconnect(callback?: () => void, code?: number, reason?: string): void;
    channel(topic: string, params?: Record<string, unknown>): Channel;
  }
}
