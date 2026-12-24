"use client";

import { Excalidraw } from "@excalidraw/excalidraw";
import "@excalidraw/excalidraw/index.css";

export default function ExcalidrawWrapper() {
  return (
    <div style={{ height: "100vh", width: "100vw" }}>
      <Excalidraw aiEnabled={false} validateEmbeddable={() => false} />
    </div>
  );
}
