nextflow.preview.dsl=2
/*
================================================================================
=                           Sinonkt Style I N I T                              =
================================================================================
*/

include './modules/nbt/utils'

if (params.exportKeySchema) exit 0, printKeySchema()
if (params.exportValueSchema) exit 0, printValueSchema()

params.MAINTAINERS = [
  'Krittin Phornsiricharoenphant (oatkrittin@gmail.com)',
  'Alisa Wilantho (alisa.wil@biotec.or.th)',
  'Sujiraporn Pakchuen (sujiraporn.pak@biotec.or.th)'
]

def schema = readAvroSchema("${workflow.projectDir}/schemas/value.avsc")
__params = getDefaultThenResolveParams(schema, params)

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



if (params.version) exit 0, workflowVersionMessage()
if (params.help) exit 0, helpMessage(schema)

/*
================================================================================
=                   Sinonkt Style Workflows definitions                        =
================================================================================
*/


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
}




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
workflow.onComplete { handleCompleteMessage() }
workflow.onError { handleErrorMessage() }
