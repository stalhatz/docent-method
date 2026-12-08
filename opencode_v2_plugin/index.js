import { Plugin } from "@opencode/plugin";

import { registerQaTools } from "./tools.js";

// The V2 bridge's two reaches, registered as typed tools scoped to the qa role:
// qa_verifier (the provisioned verifier wrapper) and qa_restore (the provisioned
// project-state cleanup helper). The registered actions are denied globally in
// opencode_v2.jsonc and allowed in the qa prompt's own permissions.
export default Plugin.define({
  id: "qa-tools",
  async setup(ctx) {
    await ctx.tool.transform((editor) => registerQaTools(editor, ctx));
  },
});
