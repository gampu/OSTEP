import fitz  # PyMuPDF
import sys

# Define a rectangle (bbox) where page numbers are located in your PDF.
# Coordinates are in points [x0, y0, x1, y1] (adjust to your PDF layout)
# Page 1: Rect(185, 565, 215, 590)
# Page 2, 4, ...: Rect(80, 60, 95, 70)
# Page 3, 5, ...: Rect(333, 60, 347, 70)


def remove_page_numbers(input_pdf, output_pdf):
    doc = fitz.open(input_pdf)
    for page in doc:
        if page.number == 0:
            rect = fitz.Rect(185, 565, 215 + 5, 590)
        elif page.number % 2 == 1:
            rect = fitz.Rect(80 + 5, 60, 95, 70)
        else:
            rect = fitz.Rect(333, 60, 347, 70)
        # Erase text within the specified rectangle
        page.add_redact_annot(rect, fill=(1, 1, 1))  # Fills with white
        page.apply_redactions()

    doc.save(output_pdf, garbage=3, deflate=True)
    doc.close()


if len(sys.argv) != 3:
    print("Usage: python3 <program_name>.py <input_file.pdf> <output_file>.pdf")
    sys.exit(1)

remove_page_numbers(sys.argv[1], sys.argv[2])
