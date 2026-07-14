import { createInertiaApp } from "@inertiajs/react";
import type { Page } from "@inertiajs/core";
import ReactDOMServer from "react-dom/server";

export function render(page: Page) {
  return createInertiaApp({
    page,
    render: ReactDOMServer.renderToString,
    resolve: async (name) => {
      return await import(`./pages/${name}.tsx`);
    },
    setup: ({ App, props }) => <App {...props} />,
  });
}
