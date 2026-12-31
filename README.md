# Image provenance and metadata check

Review embedded provenance before publishing your own site images. The job summary lists relative filenames, signal types such as `exif_generator` and integrity clashes. Signals can describe non-AI content. Unknown means no supported signal was found. Metadata can be removed or forged.

## Check site images

Place this package at `.github/actions/provenance` in a trusted checkout. Adjust the image directory in this example.

```yaml
name: Review site images
on: [pull_request]
permissions:
  contents: read
jobs:
  review:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1
        with:
          persist-credentials: false
      - uses: ./.github/actions/provenance
        id: images
        with:
          path: public/images
          fail-on-signal: 'false'
```

Use a Linux runner with local Docker and Bash. The action needs no secrets or token. Docker builds from the Dockerfile alone and downloads Python, the pinned CLI release and its dependencies. The scan runs offline with a read-only checkout. No images are uploaded. GitHub receives counts and a summary with the first 200 paths and signal labels, truncated to 240 characters per cell. Avoid sensitive filenames.

## Inputs and results

* `path` defaults to the checkout root. Select one file or a recursive directory. PNG, JPG, JPEG and WebP extensions are case-insensitive. Directory scans skip symlinks and .git. Absolute paths, parent traversal, explicitly selected symlinks and empty selections fail.
* `fail-on-signal` defaults to `false`. Set it to `true` to fail on any finding. Inspection errors always fail the step, including a CLI timeout of 60 seconds per image.
* Numeric outputs cover the full selection. `scanned` counts successful inspections, `findings` counts those with signals or clashes and `errors` counts failures. Invalid input stops before outputs are written.

Each image gets one `remove-ai-watermarks identify --no-visible --json` invocation to inspect embedded metadata including C2PA, IPTC, EXIF and XMP. This does not classify pixels, detect invisible watermarks or establish authorship.

## Verify locally

With the Python and CLI versions from the Dockerfile on PATH, run `python3 -B test_action.py -v`. Tests generate temporary images. Run `actionlint .github/workflows/test.yml` to check the smoke workflow. It expects this package at the repository root and exercises Docker on Linux.
