<<<<<<< HEAD
nextflow.enable.dsl=2
=======
nextflow.preview.dsl=2
>>>>>>> b6249ecbf283cc8738b26eb1252152ffd569836f
/*
================================================================================
=                           Sinonkt Style I N I T                              =
================================================================================
*/

<<<<<<< HEAD
include {readAvroSchema} from './modules/nbt/utils'
include {getDefaultThenResolveParams} from './modules/nbt/utils'
include {groupTupleWithoutCommonKey} from './modules/nbt/utils'
=======
include './modules/nbt/utils'
>>>>>>> b6249ecbf283cc8738b26eb1252152ffd569836f

if (params.exportKeySchema) exit 0, printKeySchema()
if (params.exportValueSchema) exit 0, printValueSchema()

params.MAINTAINERS = [
<<<<<<< HEAD
  'Lattapol',
  'Alisa Wilantho (alisa.wil@biotec.or.th)',
  'Usawadee Chaiprom (usawadee.cha@biotec.or.th)'
=======
  'Krittin Phornsiricharoenphant (oatkrittin@gmail.com)',
  'Alisa Wilantho (alisa.wil@biotec.or.th)',
  'Sujiraporn Pakchuen (sujiraporn.pak@biotec.or.th)'
>>>>>>> b6249ecbf283cc8738b26eb1252152ffd569836f
]

def schema = readAvroSchema("${workflow.projectDir}/schemas/value.avsc")
__params = getDefaultThenResolveParams(schema, params)

<<<<<<< HEAD
include {handleErrorMessage} from './modules/nbt/log' params(__params)
include {handleCompleteMessage} from './modules/nbt/log' params(__params)
include {helpMessage} from './modules/nbt/help' params(__params)
=======
include './modules/nbt/log' params(__params)
include helpMessage from './modules/nbt/help' params(__params)
include './modules/convert' params(__params)
include './modules/quality' params(__params)
include './modules/preprocess' params(__params)
include VCFstats_bcftools as VCFstats_RawData from './modules/VCFstats' params(__params)
include VCFstats_bcftools as VCFstats_Preprocess from './modules/VCFstats' params(__params)
include VCFstats_bcftools as VCFstats_PruneLD from './modules/VCFstats' params(__params)
include './modules/population_analysis' params(__params)
include './modules/gwas_analysis' params(__params)
include Admixture as AdmixtureIter1 from './modules/population_analysis' params(__params)
include Admixture as AdmixtureIter2 from './modules/population_analysis' params(__params)
include Admixture as AdmixtureIter3 from './modules/population_analysis' params(__params)


// Detect the input format. BED/BIM/FAM is a three-file PLINK dataset;
// accepting only one or two of the files causes failures later in the workflow.
def bedFile = __params.bedbimfamFile ? file("${__params.bedbimfamFile}.bed") : null
def bimFile = __params.bedbimfamFile ? file("${__params.bedbimfamFile}.bim") : null
def famFile = __params.bedbimfamFile ? file("${__params.bedbimfamFile}.fam") : null

def hasBed = bedFile != null && bedFile.exists()
def hasBim = bimFile != null && bimFile.exists()
def hasFam = famFile != null && famFile.exists()

def hasAnyBedBimFam = hasBed || hasBim || hasFam
def hasAllBedBimFam = hasBed && hasBim && hasFam


if (__params.vcf) {
    __params.vcfgzFile = __params.vcf
}

if (__params.hmp) {
    __params.hmpFile = __params.hmp
}

if (__params.vcfgzFile && file(__params.vcfgzFile).exists()) {
    params.inputs = "VCF"
} else if (__params.hmpFile && file(__params.hmpFile).exists()) {
    params.inputs = "HapMap"
} else if (hasAllBedBimFam) {
    params.inputs = "BedBimFam"
} else if (hasAnyBedBimFam) {
    error "Incomplete BED/BIM/FAM input for prefix '${__params.bedbimfamFile}'. All three files are required: .bed, .bim and .fam. Found: BED=${hasBed}, BIM=${hasBim}, FAM=${hasFam}."
} else {
    error "No valid input was found. Provide a valid VCF, HapMap, or BED/BIM/FAM dataset."
}

__params.PopGenTools = (__params.PopGenTools instanceof List) ? __params.PopGenTools : __params.PopGenTools.tokenize(',')


>>>>>>> b6249ecbf283cc8738b26eb1252152ffd569836f

if (params.version) exit 0, workflowVersionMessage()
if (params.help) exit 0, helpMessage(schema)

/*
================================================================================
=                   Sinonkt Style Workflows definitions                        =
================================================================================
*/
<<<<<<< HEAD
include { AlignmentSingle }  from './modules/alignment_bwa' params(__params)
include { AlignmentPaired }  from './modules/alignment_bwa' params(__params)
include { Mark_duplicates }  from './modules/alignment_bwa' params(__params)
include { Base_recalibrator }  from './modules/alignment_bwa' params(__params)
include { Call_GVCF }  from './modules/alignment_bwa' params(__params)
include { GenomicsDBImport }  from './modules/alignment_bwa' params(__params)
include { GenotypeGVCFs }  from './modules/alignment_bwa' params(__params)
include { Combine_finalVCF }  from './modules/alignment_bwa' params(__params)
include { VcftoBed }  from './modules/alignment_bwa' params(__params)
include { VCFtoVCFbi }  from './modules/alignment_bwa' params(__params)
include { VCFtoHMP }  from './modules/alignment_bwa' params(__params)
include { VCFtoBEDBIMFAM }  from './modules/alignment_bwa' params(__params)
include { Trimmmomatic_Single } from './modules/quality' params(__params)
include { Trimmmomatic_Paired } from './modules/quality' params(__params)
include { FastqcForPaired as FastqcForPairedBefore } from './modules/quality' params(__params)
include { FastqcForPaired as FastqcForPairedAfter } from './modules/quality' params(__params)
include { FastqcForSingle as FastqcForSingleBefore } from './modules/quality' params(__params)
include { FastqcForSingle as FastqcForSingleAfter } from './modules/quality' params(__params)
include { Qualimap } from './modules/quality' params(__params)
include { VCFtoolsBefore_stats } from './modules/quality' params(__params)
include { VCFtoolsAfter_stats } from './modules/quality' params(__params)
include { BCFtoolsBefore_stats } from './modules/quality' params(__params)
include { BCFtoolsAfter_stats } from './modules/quality' params(__params)
include { HistogramBefore } from './modules/quality' params(__params)
include { HistogramAfter } from './modules/quality' params(__params)
include { FastqcForSingle_visualize } from './modules/quality' params(__params)
include { FastqcForPaired_visualize } from './modules/quality' params(__params)
include { Qualimap_visualize } from './modules/quality' params(__params)
include { MultiQC as multiqc_fastqc_af } from './modules/quality' params(__params)
include { MultiQC as multiqc_fastqc_bf } from './modules/quality' params(__params)
include { MultiQC as multiqc_qualimap } from './modules/quality' params(__params)

def makeChrChannel(fasta) {
    Channel
        .fromPath("${fasta}.fai")
        .splitText()
        .map { line ->
            def f = line.split('\t')
            [
                chr : f[0],
                len : f[1].toLong()
            ]
        }
}


def makeWindowChannel(chr_ch, window_size) {
    chr_ch.flatMap { meta ->
        (1..meta.len).step(window_size).collect { start ->
            def end = Math.min(start + window_size - 1, meta.len)
            [
                chr    : meta.chr,
                start  : start,
                end    : end,
                region : "${meta.chr}:${start}-${end}"
            ]
        }
    }
}



workflow Alignment {
   take:
     reads_trimed

   main:
     if (__params.reads_type == "SE"){
         sortbam = AlignmentSingle(reads_trimed)
     }
     else if (__params.reads_type == "PE"){
         sortbam = AlignmentPaired(reads_trimed)
     }

     (markDup, dup_metrics)=Mark_duplicates(sortbam)

     if (__params.vcfknowsite == "on"){
        final_bam = Base_recalibrator(markDup)
     }
     else if (__params.vcfknowsite == "off"){
        final_bam = markDup
     }
     
     qmap = Qualimap(final_bam).toList()
     Qualimap_visualize(qmap)

   emit:
     final_bam
     qmap
}

workflow Callvariant {
   take:
     bam
     regions_ch

   main:
     (gvcf, gvcftbi) = Call_GVCF(bam)
     gvcf_files = gvcf.map { sid, gvcf_path -> gvcf_path }
     gvcftbi_files = gvcftbi.map { sid, gvcftbi_path -> gvcftbi_path }
     gvcf_list = gvcf_files.toList()
     gvcftbi_list = gvcftbi_files.toList()
     gvcf_by_region = regions_ch.combine(gvcf_list.toList()).combine(gvcftbi_list.toList()).map { region, gvcf, gvcftbi -> [region, gvcf, gvcftbi] }
     gendb = GenomicsDBImport(gvcf_by_region)
     (vcf,vcftbi) = GenotypeGVCFs(gendb)
     vcf_all = vcf.collect()
     vcftbi_all = vcftbi.collect()
     (final_vcf,final_vcftbi) = Combine_finalVCF(vcf_all,vcftbi_all)

   emit:
     final_vcf
     final_vcftbi
}

workflow MultiQC {
   take:
     qc_af
     qc_bf
     qualimap
     

   main:
     qc_af_results = multiqc_fastqc_af(qc_af)
     qc_bf_results = multiqc_fastqc_bf(qc_bf)
     qualimap_results = multiqc_qualimap(qualimap)

   emit:
     qc_af_results
     qc_bf_results
     qualimap_results
}


workflow Postprocess {
   take:
     vcf
     vcftbi

   main:
      
     if (__params.bi_allelic == "filter") {
        (frq1,lmiss1,tstv1,sum1) = VCFtoolsBefore_stats(vcf)
        BCFtoolsBefore_stats(vcf)
        HistogramBefore(frq1,lmiss1)
        vcf_final = VCFtoVCFbi(vcf,vcftbi)
        (frq2,lmiss2,tstv2,sum2) = VCFtoolsAfter_stats(vcf_final)
        BCFtoolsAfter_stats(vcf_final)
        HistogramAfter(frq2,lmiss2)
     }
     else if (__params.bi_allelic == "non-filter") {
        vcf_final = vcf
        (frq1,lmiss1,tstv1,sum1) = VCFtoolsBefore_stats(vcf_final)
        BCFtoolsBefore_stats(vcf_final)
        HistogramBefore(frq1,lmiss1)
        (frq2,lmiss2,tstv2,sum2) = VCFtoolsAfter_stats(vcf_final)
        BCFtoolsAfter_stats(vcf_final)
        HistogramAfter(frq2,lmiss2)
     }
 
     if (__params.export == "hmp") {
        VCFtoHMP(vcf_final)
     }
     else if (__params.export == "bedbimfam") {
        VCFtoBEDBIMFAM(vcf_final)
     }
     else if (__params.export == "both") {
        VCFtoHMP(vcf_final)
        VCFtoBEDBIMFAM(vcf_final)
     }

   emit:
     vcf_final
}


workflow QC {
   take:
     reads

   main:

     if (__params.reads_type == "SE") {     
        report_qc1 = FastqcForSingleBefore(reads)
        reads_trim = Trimmmomatic_Single(reads)
        report_qc2 = FastqcForSingleAfter(reads_trim)
        qc1 = report_qc1.map {[it[1]]}.flatten().toList()
        qc2 = report_qc2.map {[it[1]]}.flatten().toList()
        combined_qc = qc1+qc2
        sum_qc = FastqcForSingle_visualize(combined_qc)
    }
    else if (__params.reads_type == "PE") {
        report_qc1 = FastqcForPairedBefore(reads)
        reads_trim = Trimmmomatic_Paired(reads)
        report_qc2 = FastqcForPairedAfter(reads_trim)
        qc1 = report_qc1.map {[it[1]]}.flatten().toList()
        qc2 = report_qc2.map {[it[1]]}.flatten().toList()
        combined_qc = qc1+qc2
        sum_qc = FastqcForPaired_visualize(combined_qc)
    }

   emit:
     reads_trim
     qc1
     qc2
=======


def pickCVerror = { 
  init = it.init()
  cv_error = it.last().text.split("\\,").last()
  return [*init, cv_error]
}



workflow GWAS_Analysis {
  get:
    hapmapCleaned
    traits 
    modes
  main:
    merged = traits.merge(hapmapCleaned) { left, right -> [ right.first(), *left.tail(), *right.tail() ]} 
    gwasResults = GWASAnalysis(merged, modes)
  emit:
    gwasResults
}


workflow PopulationsGenetics_Analysis {
  get:
    vcfgzCleanedPruned
    bedbimfamCleanedPruned
    traits

  main:

    if (__params.PopGenTools.contains("ipcaps")){
       merged = bedbimfamCleanedPruned.merge(traits) { left, right -> [ *left, *right.tail() ] }
       ipcaps = IPCAPs(merged)
    }

     if (__params.PopGenTools.contains("admixture") || __params.PopGenTools.contains("faststructure")) {
       def ks = [(1..11), *(12..20).collate(3)]
       iter0 = Admixture(bedbimfamCleanedPruned, ks[0])
       ksIter1 = iter0.map(pickCVerror).min { it.last() }.map { it.first() == ks[0].last() ? ks[1]: [] }.flatten()
       iter1 = AdmixtureIter1(bedbimfamCleanedPruned, ksIter1)
       ksIter2 = iter0.mix(iter1).map(pickCVerror).min { it.last() }.map { it.first() == ks[1].last() ? ks[2]: [] }.flatten()
       iter2 = AdmixtureIter2(bedbimfamCleanedPruned, ksIter2)
       ksIter3 = iter0.mix(iter1, iter2).map(pickCVerror).min { it.last() }.map { it.first() == ks[2].last() ? ks[3]: [] }.flatten()
       iter3 = AdmixtureIter3(bedbimfamCleanedPruned, ksIter3)
       allIters = iter0.mix(iter1, iter2, iter3)
       minError = allIters.map(pickCVerror).min { it.last() }
       SummarizeAdmixture(minError, allIters.map { it.last() }.toList())
       best_admixture = GatherAdmixtureResults(groupTupleWithOutKey(allIters.map { [it.init().last(), it.last() ] }))

       if (__params.PopGenTools.contains("faststructure")){
          allKs = Channel.from(ks[0]).mix(ksIter1, ksIter2, ksIter3)
          FastStructureResults = StructureByFastStructure(bedbimfamCleanedPruned, allKs)
       }
     }

    if (__params.PopGenTools.contains("phylo")){
        if (__params.PhyloMethod == "DM"){
            PhyloResults = Phylogenetic_DM(vcfgzCleanedPruned)
        }
        else if (__params.PhyloMethod == "ML"){
            PhyloResults = Phylogenetic_ML(vcfgzCleanedPruned)
        }
    }

  emit:
      vcfgzCleanedPruned
}

workflow QualityControl {
  get:
    input

  main:

    vcfgzCleaned = Channel.empty()
    vcfgzCleanedPruned = Channel.empty()
    hapmapCleaned = Channel.empty()
    bedbimfamCleanedPruned = Channel.empty()

    if (__params.QCTools == "PLINK"){
       bedbimfam = input
       bedbimfamCleaned = QualityControlByPLINK(bedbimfam)
       converted = ConvertBedBimFamToHapMap(bedbimfamCleaned)
       vcfgzCleaned = converted.map { key, vcf, hmp -> [key, vcf] }
       hapmapCleaned = converted.map { key, vcf, hmp -> [key, hmp] }

       if (__params.PruneLDTools == "PLINK"){
          bedbimfamCleanedPruned = PruneLDByPLINK(bedbimfamCleaned)
          vcfgzCleanedPruned = ConvertBedBimFamToVCF(bedbimfamCleanedPruned)
       }
       else if (__params.PruneLDTools == "BCFtools"){
	  vcfgzCleanedPruned  = PruneLDByBCFtools(vcfgzCleaned)
          bedbimfamCleanedPruned  = ConvertVCFToBedBimFam(vcfgzCleanedPruned)
       }
    
     }

    else if (__params.QCTools == "BCFtools"){
       vcfgz = input
       vcfgzCleaned = QualityControlByBCFtools(input)
       hapmapCleaned = ConvertVCFToHapMap(vcfgzCleaned)

       if (__params.PruneLDTools == "PLINK"){
          bedbimfamCleaned = ConvertVCFToBedBimFam(vcfgzCleaned)
          bedbimfamCleanedPruned = PruneLDByPLINK(bedbimfamCleaned)
          vcfgzCleanedPruned = ConvertBedBimFamToVCF(bedbimfamCleanedPruned)
       }
       else if (__params.PruneLDTools == "BCFtools"){
	  vcfgzCleanedPruned  = PruneLDByBCFtools(vcfgzCleaned)
          bedbimfamCleanedPruned  = ConvertVCFToBedBimFam(vcfgzCleanedPruned)
       }
    }

  emit:
    vcfgzCleaned
    vcfgzCleanedPruned
    hapmapCleaned
    bedbimfamCleanedPruned
>>>>>>> b6249ecbf283cc8738b26eb1252152ffd569836f
}




<<<<<<< HEAD

/*
================================================================================
=                           Sinonkt Style M A I N                              =
================================================================================
*/

workflow {
  println(__params)

  chr_ch     = makeChrChannel(__params.reference)
  regions_ch = makeWindowChannel(chr_ch, __params.window_size)

  if (__params.reads_type == "SE"){
     reads = Channel.fromPath("${__params.input}/*.fastq.gz")
      .map { file -> def sampleID = file.name.replaceFirst(/\.fastq\.gz$/, "")
             [ sampleID, file ]}
     reads.view()
  }

  else if (__params.reads_type == "PE"){
     reads = Channel.fromFilePairs("${__params.input}/*{1,2}.fastq.gz")
     .map {[it.first(), *it.last()]}
     reads.view()
  }

  (reads_trim,qc1,qc2) = QC(reads)
  (final_bam,qmap) = Alignment(reads_trim)
  MultiQC(qc1,qc2,qmap)
  (vcf, vcftbi) = Callvariant(final_bam,regions_ch)
  Postprocess(vcf, vcftbi)


//  (vcf, vcftbi) = CombineGVCF(gvcf, gvcftbi)
//  (bedd,bimm,famm,hmp) = VCF_Stats(vcf, vcftbi)

//  vcfgz = Channel.fromPath("${__params.input}/*g.vcf.gz")
//    .map { file ->
//        def sample = file.baseName.tokenize('.')[0]
//        return [sample, file]
//     }

}

=======
workflow {
  println("====================")
  println(__params)
  println("====================")
  
  
  if (params.inputs == "HapMap" ) {
     hmps = Channel.fromPath(__params.hmpFile).map{ [it.name.split("\\.").first(), it] }
     hmps.view()
     traits = Channel.fromPath(__params.traitsFile)
       .map{
       traitsHeader = file(it).text.readLines().first().split("\\t")
       [ it.name.split("\\.").first(), traitsHeader.takeRight(traitsHeader.size()-2), it ] }
     traits.view()
     vcfgz = ConvertHapMapToVCF(hmps)
     VCFstats_RawData(vcfgz)

     if (__params.QCTools == "PLINK"){
           input = ConvertHapMapToBedBimFam(hmps)
     }
     else if (__params.QCTools == "BCFtools"){
           input =  vcfgz 
     }      
     (vcfgzCleaned, vcfgzCleanedPruned, hapmapCleaned, bedbimfamCleanedPruned) = QualityControl(input)
     
     if (__params.analyze == "GWAS"){
        GWAS_Analysis(hapmapCleaned, traits, Channel.from(__params.method))
        VCFstats_Preprocess(vcfgzCleaned)
     }

     else if (__params.analyze == "PopGen"){
        PopulationsGenetics_Analysis(vcfgzCleanedPruned, bedbimfamCleanedPruned, traits)
        VCFstats_Preprocess(vcfgzCleaned)
        VCFstats_PruneLD(vcfgzCleanedPruned)
     }
    
     else if (__params.analyze == "BOTH"){
        GWAS_Analysis(hapmapCleaned, traits, Channel.from(__params.method))
        VCFstats_Preprocess(vcfgzCleaned)
        PopulationsGenetics_Analysis(vcfgzCleanedPruned, bedbimfamCleanedPruned, traits)
        VCFstats_PruneLD(vcfgzCleanedPruned)
     }
  }

  else if (params.inputs == "VCF" ) {
     vcfgz = Channel.fromPath(__params.vcfgzFile).map{ [it.name.split("\\.").first(), it] }
     vcfgz.view()
     traits = Channel.fromPath(__params.traitsFile)
       .map{
       traitsHeader = file(it).text.readLines().first().split("\\t")
       [ it.name.split("\\.").first(), traitsHeader.takeRight(traitsHeader.size()-2), it ] }
     traits.view()
     VCFstats_RawData(vcfgz)

     if (__params.QCTools == "PLINK"){
           input = ConvertVCFToBedBimFam(vcfgz)
     }
     else if (__params.QCTools == "BCFtools"){
           input = vcfgz 
     }

     (vcfgzCleaned, vcfgzCleanedPruned, hapmapCleaned, bedbimfamCleanedPruned) = QualityControl(input)


     if (__params.analyze == "GWAS"){
        GWAS_Analysis(hapmapCleaned, traits, Channel.from(__params.method))
        VCFstats_Preprocess(vcfgzCleaned)
     }

     else if (__params.analyze == "PopGen"){
        PopulationsGenetics_Analysis(vcfgzCleanedPruned, bedbimfamCleanedPruned, traits)
        VCFstats_Preprocess(vcfgzCleaned)
        VCFstats_PruneLD(vcfgzCleanedPruned)
     }
    
     else if (__params.analyze == "BOTH"){
        GWAS_Analysis(hapmapCleaned, traits, Channel.from(__params.method))
        VCFstats_Preprocess(vcfgzCleaned)
        PopulationsGenetics_Analysis(vcfgzCleanedPruned, bedbimfamCleanedPruned, traits)
        VCFstats_PruneLD(vcfgzCleanedPruned)
     }
  }

  else if (params.inputs == "BedBimFam" ) {
     // Keep the same data flow as the VCF and HapMap branches:
     // create the keyed BED/BIM/FAM tuple, convert to VCF only when
     // BCFtools is selected, then use the shared QualityControl workflow.
     def prefix = file(__params.bedbimfamFile)
     bedbimfam = Channel.of([prefix.baseName,
                             file("${__params.bedbimfamFile}.bed"),
                             file("${__params.bedbimfamFile}.bim"),
                             file("${__params.bedbimfamFile}.fam")])
     bedbimfam.view()

     traits = Channel.fromPath(__params.traitsFile)
       .map {
         traitsHeader = file(it).text.readLines().first().split("\\t")
         [ it.name.split("\\.").first(), traitsHeader.takeRight(traitsHeader.size()-2), it ]
       }
     traits.view()

     // Raw-data statistics use the VCF representation, as in the other inputs.
     vcfgz = ConvertBedBimFamToVCF(bedbimfam)
     VCFstats_RawData(vcfgz)

     if (__params.QCTools == "PLINK") {
        input = bedbimfam
     }
     else if (__params.QCTools == "BCFtools") {
        input = vcfgz
     }
     else {
        error "Unsupported QCTools '${__params.QCTools}'. Select PLINK or BCFtools."
     }

     (vcfgzCleaned, vcfgzCleanedPruned, hapmapCleaned, bedbimfamCleanedPruned) = QualityControl(input)

     if (__params.analyze == "GWAS") {
        GWAS_Analysis(hapmapCleaned, traits, Channel.from(__params.method))
        VCFstats_Preprocess(vcfgzCleaned)
     }
     else if (__params.analyze == "PopGen") {
        PopulationsGenetics_Analysis(vcfgzCleanedPruned, bedbimfamCleanedPruned, traits)
        VCFstats_Preprocess(vcfgzCleaned)
        VCFstats_PruneLD(vcfgzCleanedPruned)
     }
     else if (__params.analyze == "BOTH") {
        GWAS_Analysis(hapmapCleaned, traits, Channel.from(__params.method))
        VCFstats_Preprocess(vcfgzCleaned)
        PopulationsGenetics_Analysis(vcfgzCleanedPruned, bedbimfamCleanedPruned, traits)
        VCFstats_PruneLD(vcfgzCleanedPruned)
     }
     else {
        error "Unsupported analysis mode '${__params.analyze}'. Select GWAS, PopGen or BOTH."
     }
  }
}
>>>>>>> b6249ecbf283cc8738b26eb1252152ffd569836f
workflow.onComplete { handleCompleteMessage() }
workflow.onError { handleErrorMessage() }
