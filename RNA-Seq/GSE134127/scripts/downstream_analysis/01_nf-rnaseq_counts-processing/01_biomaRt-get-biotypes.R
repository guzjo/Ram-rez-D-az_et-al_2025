# load required packages

if( !require( "pacman" ) ) {
  install.packages( "pacman" )
}

pacman::p_load("vroom", 
               "glue",
               "BiocManager",
               "biomaRt",
               "tidyverse")

# date
date <- ymd(Sys.Date())


# load data
GSE134127_hg38_counts <- vroom("path_to_raw_counts/GSE134127_nf-core_rna-seq/results/GSE134127_nf-rnaseq_star-salmon_hg38_results/star_salmon/salmon.merged.gene_counts.tsv") %>% 
  rename("ensembl_gene_id" = "gene_id")



# biomaRt functions -------------------------------------------------------

# use biomart
# ensembl 112
ensembl112 <- useEnsembl(biomart = "genes",
                         dataset = "hsapiens_gene_ensembl",
                         version = 112)


# list available datasets from ensembl object
datasets <- listDatasets(ensembl112)
datasets

# get filters 
filters <- listFilters(ensembl112)
filters

# get attributes 
attr <- listAttributes(ensembl112)
attr



# get genenames
GSE134127_hg38_biomart.annotation <- getBM(filters = 'ensembl_gene_id',
                                           attributes = c('ensembl_gene_id',
                                                          'gene_biotype'),
                                           values = GSE134127_hg38_counts$ensembl_gene_id, 
                                           mart = ensembl112)



# join biomart annotation and deseq matrix with gene ids
GSE134127_hg38_biotypes <- left_join(GSE134127_hg38_counts, 
                                     GSE134127_hg38_biomart.annotation, 
                                                 by = "ensembl_gene_id")


# export table
write.csv(x = GSE134127_hg38_biotypes, 
          file = glue("path_to_results/GSE134127_nf-core_rna-seq/results/GSE134127_nf-rnaseq_star-salmon_hg38_results/gene-counts-processing_biotypes/GSE134127_hg38_gene-counts-biotypes_{date}.csv"),
          quote = F,
          row.names = F)
