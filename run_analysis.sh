#!/bin/bash
set -e

# Clear and build results directory
rm -rf results
mkdir -p results

echo "Starting Subsampling Pipeline..."

# ============================================
# TIER 1: 100% Data
# ============================================
echo "--------------------------------------------"
echo "Running Tier: 1.00 (100% Depth)"
echo "--------------------------------------------"
cp data/sample.bam results/sub_1.00.bam
samtools index results/sub_1.00.bam

bcftools mpileup -d 1000 -f data/ref.fa results/sub_1.00.bam | \
bcftools call -m -v -o results/var_1.00.vcf
grep -v "^#" results/var_1.00.vcf | wc -l > results/count_1.00.txt
echo "Completed tier 1.00. Variants called: $(cat results/count_1.00.txt)"

# ============================================
# TIER 2: 50% Data (-s 42.50 sets seed 42, 50% reads)
# ============================================
echo "--------------------------------------------"
echo "Running Tier: 0.50 (50% Depth)"
echo "--------------------------------------------"
samtools view -b -s 42.50 data/sample.bam > results/sub_0.50.bam
samtools index results/sub_0.50.bam

bcftools mpileup -d 1000 -f data/ref.fa results/sub_0.50.bam | \
bcftools call -m -v -o results/var_0.50.vcf
grep -v "^#" results/var_0.50.vcf | wc -l > results/count_0.50.txt
echo "Completed tier 0.50. Variants called: $(cat results/count_0.50.txt)"

# ============================================
# TIER 3: 25% Data (-s 42.25 sets seed 42, 25% reads)
# ============================================
echo "--------------------------------------------"
echo "Running Tier: 0.25 (25% Depth)"
echo "--------------------------------------------"
samtools view -b -s 42.25 data/sample.bam > results/sub_0.25.bam
samtools index results/sub_0.25.bam

bcftools mpileup -d 1000 -f data/ref.fa results/sub_0.25.bam | \
bcftools call -m -v -o results/var_0.25.vcf
grep -v "^#" results/var_0.25.vcf | wc -l > results/count_0.25.txt
echo "Completed tier 0.25. Variants called: $(cat results/count_0.25.txt)"

echo "Pipeline finished successfully!"
