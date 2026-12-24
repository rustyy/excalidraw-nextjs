"use client";

import dynamic from "next/dynamic";

declare global {
  interface Window {
    EXCALIDRAW_ASSET_PATH?: string;
  }
}

// Must be set before @excalidraw/excalidraw evaluates so initial UI fonts load
// from /excalidraw-assets/ instead of falling back to esm.sh.
if (typeof window !== "undefined") {
  window.EXCALIDRAW_ASSET_PATH = "/excalidraw-assets/";
}

// Excalidraw relies on browser APIs, so it must not render on the server.
const ExcalidrawWrapper = dynamic(() => import("./excalidraw-wrapper"), {
  ssr: false,
});

export default function Home() {
  return <ExcalidrawWrapper />;
}
