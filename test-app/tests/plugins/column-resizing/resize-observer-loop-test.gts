import { render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { headlessTable } from "@universal-ember/table";
import { ColumnResizing } from "@universal-ember/table/plugins/column-resizing";
import { requestAnimationFrameSettled } from "@universal-ember/table/test-support";

import { TestStyles } from "./utils.gts";

module("Plugins | resizing | ResizeObserver", function (hooks) {
  setupRenderingTest(hooks);

  test("new widths that change the height of the table cause no ResizeObserver loop", async function (assert) {
    const errors: string[] = [];
    const record = (event: ErrorEvent) => {
      errors.push(event.message);
      event.preventDefault();
    };

    window.addEventListener("error", record);

    try {
      const headless = headlessTable(this, {
        columns: () => [
          {
            name: "A long header that wraps a lot in a narrow column",
            key: "A",
          },
          { name: "B", key: "B" },
        ],
        data: () => [] as unknown[],
        plugins: [ColumnResizing],
      });

      await render(
        <template>
          <TestStyles />
          <div style="width: 600px">
            <div {{headless.modifiers.container}}>
              <table>
                <thead>
                  <tr>
                    {{#each headless.columns as |column|}}
                      <th
                        {{headless.modifiers.columnHeader column}}
                      >{{column.name}}</th>
                    {{/each}}
                  </tr>
                </thead>
              </table>
            </div>
          </div>
        </template>,
      );

      await requestAnimationFrameSettled();
      await requestAnimationFrameSettled();

      assert.notStrictEqual(
        (document.querySelector("th") as HTMLElement).style.width,
        "128px",
        "the columns share the width of the container",
      );
      assert.deepEqual(errors, []);
    } finally {
      window.removeEventListener("error", record);
    }
  });
});
