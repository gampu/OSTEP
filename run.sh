#!/bin/bash 
BASE_URL="https://pages.cs.wisc.edu/~remzi/OSTEP/"
 
# Ignore dedication, preface and dialogues as
# 1. They aren't very important.
# 2. Their page numbering erasure would need special handling.  
chapters=(
    ## Intro.
    # "dedication.pdf"
    # "preface.pdf"
    # "toc.pdf" This TOC carries no meaning within our generated PDF.
    # "dialogue-threeeasy.pdf"
    "intro.pdf"

    ## Virtualization.
    # "dialogue-virtualization.pdf"
     "cpu-intro.pdf"
     "cpu-api.pdf"
     "cpu-mechanisms.pdf"
     "cpu-sched.pdf"
     "cpu-sched-mlfq.pdf"
     "cpu-sched-lottery.pdf"
     "cpu-sched-multi.pdf"
    # "cpu-dialogue.pdf"
    # "dialogue-vm.pdf"
    "vm-intro.pdf"
    "vm-api.pdf"
    "vm-mechanism.pdf"
    "vm-segmentation.pdf"
    "vm-freespace.pdf"
    "vm-paging.pdf"
    "vm-tlbs.pdf"
    "vm-smalltables.pdf"
    "vm-beyondphys.pdf"
    "vm-beyondphys-policy.pdf"
    "vm-complete.pdf"
    # "vm-dialogue.pdf"

    ## Concurrency.
    # "dialogue-concurrency.pdf"
    "threads-intro.pdf"
    "threads-api.pdf"
    "threads-locks.pdf"
    "threads-locks-usage.pdf"
    "threads-cv.pdf"
    "threads-sema.pdf"
    "threads-bugs.pdf"
    "threads-events.pdf"
    # "threads-dialogue.pdf"

    ## Persistence.
    # "dialogue-persistence.pdf"
    "file-devices.pdf"
    "file-disks.pdf"
    "file-raid.pdf"
    "file-intro.pdf"
    "file-implementation.pdf"
    "file-ffs.pdf"
    "file-journaling.pdf"
    "file-lfs.pdf"
    "file-ssd.pdf"
    "file-integrity.pdf"
    # "file-dialogue.pdf"
    # "dialogue-distribution.pdf"
    "dist-intro.pdf"
    "dist-nfs.pdf"
    "dist-afs.pdf"
    # "dist-dialogue.pdf"

    ## Security.
    # "dialogue-security.pdf"
    "security-intro.pdf"
    "security-authentication.pdf"
    "security-access.pdf" 
    "security-crypto.pdf"
    "security-distributed.pdf"

    ## Appendices.
    # "dialogue-vmm.pdf"
    "vmm-intro.pdf"
    # "dialogue-monitors.pdf"
    "threads-monitors.pdf"
    # "dialogue-labs.pdf"
    "lab-tutorial.pdf" 
    "lab-projects-systems.pdf"
    "lab-projects-xv6.pdf"
)

# Create a directory for our work. This keeps the code directory clean.
mkdir -p build
cd build

# Input whether to start from fresh or consider leftover downloaded files.
read -p "Do you want a fresh download of all files(y) or want to reuse already downloaded files(n)?: " answer
fresh=false
if [[ "$answer" =~ ^[Yy]$ ]]; then
    fresh=true
fi

# Clean previous work.
if [[ "$fresh" == true ]]; then
    rm -f *
fi 

for chapter in "${chapters[@]}"; do
    # Skip if not a fresh build and file already exists.
    if [[ "$fresh" == false && -f "$chapter" ]]; then
        echo "$chapter already exists."
        continue
    fi

    url="$BASE_URL$chapter"
    curl -silent --insecure $url --output file.pdf
    if [[ $? -ne 0 ]]; then
        echo "Downloading $url failed. Please try again."
        exit 1
    fi
    echo "Downloaded $chapter."
    python3 ../book.py file.pdf test.pdf
    if [[ $? -ne 0 ]]; then
        echo "Page number erasure for $chapter failed. Please try again."
        exit 1
    fi
    rm file.pdf
    mv test.pdf $chapter
done

for ((i=0; i<2; i++)); do
    pdflatex -halt-on-error ../book.tex
    if [[ $? -ne 0 ]]; then
        echo "Book construction failed. Please check output and debug."
        exit 1
    fi
done
