import fitz  # PyMuPDF
import sys

# Process chapter PDFs to remove their original page numbering by
# having a white box over the rectangle containing it.
# Rectangle format: [x0, y0, x1, y1] where x0 and y0 denote the top left
# coordinate and x1 and y1 denote the bottom right.
# Page 1 has the number 1 at Rect(185, 565, 215, 590).
# Even page numbers are at: Rect(80, 60, 95, 70).
# Odd page numbers from 3 are at: Rect(333, 60, 347, 70).
# They were found with https://www.signiflow.com/xy.


def remove_page_numbers(input_pdf, output_pdf):
    doc = fitz.open(input_pdf)
    for page in doc:
        if page.number == 0:
            rect = fitz.Rect(185, 565, 215 + 5, 590)
        elif page.number % 2 == 1:
            rect = fitz.Rect(80 + 5, 60, 95, 70)
        else:
            rect = fitz.Rect(333, 60, 347, 70)
        # Erase text within the specified rectangle.
        page.add_redact_annot(rect, fill=(1, 1, 1))  # Fills with white.
        page.apply_redactions()

    doc.save(output_pdf, garbage=3, deflate=True)
    doc.close()


if len(sys.argv) != 3:
    print("Usage: python3 <program_name>.py <input_file.pdf> <output_file>.pdf")
    sys.exit(1)

remove_page_numbers(sys.argv[1], sys.argv[2])
