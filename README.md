# Sequencing Subsampling & Variant-Calling Depth Benchmark

A bash + samtools/bcftools + R pipeline that subsamples an aligned BAM file at 100%, 50%, and 25% read depth, calls variants at each tier with `bcftools`, and plots how the number of detected variants changes with depth.

## Requirements

```bash
conda create -n variant_env -c bioconda -c conda-forge samtools bcftools r-base r-ggplot2 -y
conda activate variant_env
```

## Project structure

```
.
├── data/
│   ├── make_test_data.py   # generates ref.fa + sample.bam
│   ├── ref.fa               # reference FASTA (indexed)
│   └── sample.bam            # aligned, sorted, indexed reads
├── results/                  # created by run_analysis.sh
├── run_analysis.sh
├── plot_results.R
└── subsampling_variant_plot.png
```

## Procedure

**1. Generate the reference and aligned reads**

```bash
cd data
python3 make_test_data.py
samtools view -b sample.sam > sample.unsorted.bam
samtools sort sample.unsorted.bam -o sample.bam
samtools index sample.bam
samtools faidx ref.fa
rm sample.sam sample.unsorted.bam
cd ..
```

This creates a 2000 bp reference (`chr1`) with 10 known true SNP sites and ~3x average coverage from simulated reads — low enough that subsampling visibly affects variant recovery.

**2. Run the subsampling + variant-calling pipeline**

```bash
bash run_analysis.sh
```

For each depth tier (100%, 50%, 25%), this:
- subsamples `data/sample.bam` with `samtools view -s <seed>.<fraction>`
- indexes the subsampled BAM
- calls variants with `bcftools mpileup | bcftools call -m -v`
- counts variant records into `results/count_<tier>.txt`

**3. Plot the results**

```bash
Rscript plot_results.R
```

Reads the three count files and saves `subsampling_variant_plot.png`.

## Results

| Subsampling Depth | Variants Detected (of 10 known) |
|---|---|
| 100% | 10 |
| 50%  | 9  |
| 25%  | 5  |

![Subsampling variant plot](subsampling_variant_plot.png)

As coverage drops, variant detection sensitivity drops with it — at 25% depth (~0.75x average), nearly half of the true variant sites no longer have enough supporting reads for a confident call. This pipeline is built on synthetic data with known ground-truth variants specifically so the trend reflects a real depth effect rather than noise.
