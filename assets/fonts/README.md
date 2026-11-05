# Fonts for PDF export

The PDF report service (`lib/core/services/pdf_report_service.dart`) embeds an Arabic-capable
TrueType font so that the generated PDF renders Arabic/RTL text correctly.

Place the following files here (they are **not** committed because they are binary font files):

- `Cairo-Regular.ttf`
- `Cairo-Bold.ttf`

You can download the Cairo font from Google Fonts:
https://fonts.google.com/specimen/Cairo

If these files are missing, the PDF export will show a clear error message asking you to add them.
The rest of the app uses the `google_fonts` package and does not depend on these files.
