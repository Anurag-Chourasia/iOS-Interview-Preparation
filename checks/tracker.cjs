const { chromium } = require("playwright"),
  assert = require("node:assert/strict"),
  fs = require("node:fs");
(async () => {
  const browser = await chromium.launch({ channel: "chrome" });
  const url = process.argv[2] || "http://127.0.0.1:48762/";
  const backup = async (p) => {
    await p
      .locator("details")
      .first()
      .evaluate((e) => (e.open = true));
    const [download] = await Promise.all([
      p.waitForEvent("download"),
      p.click("#backup"),
    ]);
    return JSON.parse(fs.readFileSync(await download.path(), "utf8"));
  };
  try {
    for (const width of [360, 1200]) {
      const c = await browser.newContext({ viewport: { width, height: 800 } });
      c.setDefaultTimeout(12000);
      const a = await c.newPage(),
        b = await c.newPage(),
        q = await c.newPage();
      await Promise.all([
        a.goto(url),
        b.goto(url),
        q.goto(url + "questions.html#Q001"),
      ]);
      await a.click("#done");
      await b.waitForSelector('#summary:text("1 of 30 done")');
      await q.click("#Q001 button[value=d]");
      assert.match(
        await q.getAttribute("#Q001 .feedback", "href"),
        /correction.md.*Q001/,
      );
      const intervals = await q.evaluate(() => {
        const trial = Recall.blank(),
          id = "Q001",
          day = 86400000;
        const results = [];
        for (let i = 0; i < 5; i++) {
          if (i) trial.schedule[id][0] = Date.now() - 1;
          Recall.mark(trial, id, "d");
          const due = trial.schedule[id][0];
          results.push(Math.round((due - Date.now()) / day));
          for (let tap = 0; tap < 4; tap++) Recall.mark(trial, id, "d");
          if (trial.schedule[id][0] !== due)
            throw Error("Early practice moved the review date");
        }
        for (const mark of ["r", "r", "d", "r"]) Recall.mark(trial, id, mark);
        results.push(...trial.schedule[id].slice(1));
        trial.schedule[id][0] = Date.now() - 1;
        Recall.mark(trial, id, "r");
        results.push(trial.schedule[id][2]);
        Recall.mark(trial, id, "-");
        if (trial.schedule[id]) throw Error("Clear did not reset the review");
        return results;
      });
      assert.deepEqual(intervals, [1, 3, 7, 14, 14, 0, 1, 2]);
      const copy = await backup(b);
      assert.equal(copy.marks[30][0], 3);
      assert.equal(copy.recall.marks[0], "d");
      await b.selectOption("#plan", "7");
      await a.reload();
      await a.selectOption("#plan", "30");
      assert.equal(await a.textContent("#summary"), "1 of 30 done");
      await Promise.all([a.click("#done"), b.click("#review")]);
      const both = await backup(b);
      assert.deepEqual(both.marks[30].slice(0, 2), [3, 3]);
      assert.equal(both.marks[7][0], 1);
      await a.click("#undo");
      const undone = await backup(a);
      assert.deepEqual(undone.marks[30].slice(0, 2), [3, null]);
      assert.equal(undone.marks[7][0], 1);
      await a.selectOption("#plan", "7");
      await a.selectOption("#day", "0");
      await a.click("#done");
      await b.waitForSelector("#undo", { state: "hidden" });
      b.once("dialog", (d) => d.accept());
      await b.setInputFiles("#file", {
        name: "test.json",
        mimeType: "application/json",
        buffer: Buffer.from(JSON.stringify(copy)),
      });
      await b.waitForSelector('#notice:text("Backup restored")');
      await a.waitForSelector('#summary:text("0 of 7 done")');
      assert.deepEqual((await backup(a)).marks, copy.marks);
      await b.selectOption("#plan", "90");
      await b.selectOption("#day", "84");
      assert.equal(
        await b.getAttribute("#drill", "href"),
        "questions.html#C36",
      );
      await b.selectOption("#day", "85");
      assert.match(
        decodeURIComponent(await b.getAttribute("#feedback", "href")),
        /90-day plan, day 86/,
      );
      await b.click("#drill");
      await b.waitForSelector("#round7[open]");
      await a.selectOption("#day", "0");
      await a.evaluate(() => {
        Storage.prototype.setItem = () => {
          throw Error("quota");
        };
      });
      await a.click("#done");
      await a.click("#done");
      assert.deepEqual((await backup(a)).marks[7].slice(0, 2), [3, 3]);
      console.log(
        width,
        "cross-tab progress, backup, simultaneous writes, undo, restore, quota passed",
      );
      await c.close();
    }
  } finally {
    await browser.close();
  }
})().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
