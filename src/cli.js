import { writeFileSync } from "node:fs";
import { parseArgs } from "node:util";
import { formatList, toMarkdown } from "./format.js";
import { add, load, pageCount, paginate, save } from "./notes.js";

export function run(
  argv,
  { file = "notes.json", print = console.log, printErr = console.error } = {},
) {
  const [command, ...args] = argv;
  try {
    switch (command) {
      case "add": {
        const text = args.join(" ").trim();
        if (!text) {
          printErr("Note text is required.");
          return 1;
        }
        const notes = add(load(file), text);
        save(file, notes);
        print(`Added note ${notes.length}`);
        return 0;
      }
      case "list": {
        const { values } = parseArgs({
          args,
          options: {
            page: { type: "string", default: "1" },
            json: { type: "boolean", default: false },
          },
        });
        const notes = load(file);
        const page = Number(values.page);
        if (values.json) {
          print(JSON.stringify(paginate(notes, page), null, 2));
          return 0;
        }
        print(formatList(paginate(notes, page)));
        if (notes.length > 10) print(`Page ${page} of ${pageCount(notes.length)}`);
        return 0;
      }
      case "export": {
        const { values } = parseArgs({
          args,
          options: { output: { type: "string" } },
        });
        writeFileSync(values.output, toMarkdown(load(file)));
        print(`Exported to ${values.output}`);
        return 0;
      }
      default:
        printErr("Usage: qn <add|list|export>");
        return 1;
    }
  } catch (error) {
    printErr(error.message);
    return 2;
  }
}
