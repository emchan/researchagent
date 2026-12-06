# Understanding Popular LLM Architectures and Trends

Goal: research popular large language model (LLM) architectures and trends,
then produce a single self-contained, interactive HTML report.

## Sources

- Use web search to find LLM survey papers from [arxiv.org](https://arxiv.org)
  in HTML format (e.g. `https://arxiv.org/html/<id>`).
- Extract popular LLM architectures from those survey papers.
- Refer to [Hugging Face](https://huggingface.co/models) for the most-starred
  (most-liked) LLM models.
- Check [llama.cpp](https://github.com/ggml-org/llama.cpp) and
  [Hugging Face Transformers](https://github.com/huggingface/transformers)
  for model support of popular models.

## Deliverable

Write `llm-research-{MODELNAME}-{DATE}.html` — one self-contained file (no build step, no external
assets) — with:

### Chapter 1 - Overview of popular LLM models

- Model architecture overview infographic showing major architectures.
- LLM fundamentals explaining the basic mathematics of how LLMs work.
- A minimal PyTorch example of a simple LLM.

### Chapter 2 - The evolution of LLMs

- Charts showing the progression of LLMs on a timeline.
- An analysis of LLM parameter count over time.
- An infographic showing LLM performance on benchmarks over time.

### Chapter 3 - Where LLMs are headed

- A summary of the most ancestral LLM mechanisms, including graphics.
- An infographic showing how LLMs have evolved over time.
- A discussion of current limits of LLMs and proposed research to address
  these issues.

### References

- Numbered references linking back to sources (survey papers, model cards,
  repositories).

## Interaction and page features

- Make all infographics and charts interactive.
- Create a subagent to review the content for visual polish and accuracy.
  Use Playwright to ensure that all graphics, charts, tables render correctly
  and that no labels/titles overlap.
- Floating warning that the document was AI generated and may have mistakes.
- State which model produced this file and on what date
- Text-to-speech on the page:
  - show estimated time remaining (ETA),
  - remember current position across reloads,
  - highlight the sentence currently being read.
- Outline view on the left side of the page.

## Accuracy notes

- Distinguish facts read from sources from inference; mark approximate or
  unreported numbers (e.g. parameter counts, benchmark scores) as approximate.
- Keep model-support claims for llama.cpp and Transformers tied to the checked
  repository versions.
