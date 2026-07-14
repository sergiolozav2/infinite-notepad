import { createInertiaApp } from "@inertiajs/react";
import { hydrateRoot } from "react-dom/client";

createInertiaApp({
  resolve: async (name) => {
    return await import(`./pages/${name}.tsx`);
  },
  setup({ el, App, props }) {
    hydrateRoot(el, <App {...props} />);
  },
});
