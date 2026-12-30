# Independent base R replay of actual archive metadata: no respondent records.
args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args)==2)
zip <- args[1]; out <- args[2]
readtsv <- function(n) read.delim(file.path(out,n),sep="\t",quote="",colClasses="character",check.names=FALSE)
items <- readtsv("childhood-item-map.tsv")
vals <- readtsv("childhood-value-labels.tsv")
support <- readtsv("support-field-map.tsv")
roster <- readtsv("outcome-roster-metadata.tsv")
member <- function(suffix) {
 x <- unzip(zip,list=TRUE)$Name
 x <- x[endsWith(tolower(x),suffix)]
 stopifnot(length(x)==1); x
}
conn <- unz(zip,member(".sdf"),open="r",encoding="latin1")
raw <- readLines(conn,warn=FALSE); close(conn)
ref <- trimws(substr(raw,1,11))
good <- grepl("^[A-Z][0-9]{5}\\.[0-9]{2}$",ref)
sdf <- data.frame(ref=ref[good],year=trimws(substr(raw[good],12,17)),question=trimws(substr(raw[good],201,nchar(raw[good]))),description=trimws(substr(raw[good],18,200)),stringsAsFactors=FALSE)
stopifnot(nrow(sdf)==86938,!anyDuplicated(sdf$ref))
conn <- unz(zip,member(".csv"),open="r")
hdr <- strsplit(readLines(conn,n=1,warn=FALSE),",",fixed=TRUE)[[1]]
close(conn)
stopifnot(all(grepl('^"[A-Z][0-9]{7}"$',hdr)))
hdr <- substr(hdr,2,nchar(hdr)-1)
stopifnot(length(hdr)==nrow(sdf),!anyDuplicated(hdr),setequal(hdr,gsub(".","",sdf$ref,fixed=TRUE)))
compare <- function(tbl) {
  j <- match(tbl$ref,sdf$ref)
  stopifnot(!anyNA(j),identical(tbl$year,sdf$year[j]),identical(tbl$question,sdf$question[j]),identical(tbl$description,sdf$description[j]))
}
compare(items);compare(support)
stopifnot(nrow(items)==34,nrow(vals)==108,nrow(support)==52)
# Independently extract selected CDB codes and labels without exporting frequencies.
conn <- unz(zip,member(".cdb"),open="r",encoding="latin1")
active <- NA_character_; labs <- list(); heads <- list()
repeat {
  block <- readLines(conn,n=20000,warn=FALSE)
  if(length(block)==0) break
  keep <- grep("^[A-Z][0-9]{5}\\.[0-9]{2}[[:space:]]+\\[|^[[:space:]]*[0-9]+[[:space:]]+-?[0-9]+[[:space:]]+",block)
  for(l in block[keep]) {
    if(grepl("^[A-Z][0-9]{5}\\.[0-9]{2}[[:space:]]+\\[",l)) {
      rr <- substr(l,1,9)
      active <- if(rr %in% items$ref) rr else NA_character_
      if(!is.na(active)) {
        stopifnot(is.null(heads[[active]]))
        q <- sub("^.*\\[([^]]+)\\][[:space:]]+Survey Year:.*$","\\1",l)
        yr <- sub("^.*Survey Year:[[:space:]]*([^[:space:]]+).*$","\\1",l)
        heads[[active]] <- c(q,yr)
      }
    } else if(!is.na(active)) {
      # Drop the frequency before storing the code+label.
      cl <- sub("^[[:space:]]*[0-9]+[[:space:]]+","",l)
      code <- sub("^(-?[0-9]+)[[:space:]]+.*$","\\1",cl)
      lab <- toupper(trimws(sub("^-?[0-9]+[[:space:]]+","",cl)))
      labs[[length(labs)+1L]] <- paste(active,code,lab,sep="\t")
    }
  }
}
close(conn)
stopifnot(length(heads)==nrow(items),length(labs)==nrow(vals))
for(i in seq_len(nrow(items))) stopifnot(identical(heads[[items$ref[i]]],c(items$question[i],items$year[i])))
stopifnot(identical(sort(unlist(labs)),sort(paste(vals$ref,vals$code,vals$label,sep="\t"))))
# Independently enumerate the roster structure; count != observed jobs/persons.
for(i in seq_len(nrow(roster))) {
  yr <- roster$year[i]
  for(f in c("OCC2000","JOB-HISTORY_UID","JOB-HISTORY_CURRFLAG")){
    ii <- sdf$year==yr & grepl(paste0("^",f,"\\.[0-9]{2}$"),sdf$question)
    ids <- sort(as.integer(sub("^.*\\.","",sdf$question[ii])))
    stopifnot(length(ids)==as.integer(roster[[paste0(f,"_slots")]][i]),
              paste(ids,collapse=",")==roster[[paste0(f,"_slot_ids")]][i])
  }
}
stopifnot(all(roster$OCC2000_slots=="5"),all(as.integer(roster[["JOB-HISTORY_UID_slots"]])>5))
# Semantic anchors: known format changes / nonresponse codes.
label <- function(ref,code) vals$label[vals$ref==ref & vals$code==as.character(code)]
stopifnot(label("C13759.00",1)=="ALMOST EVERY DAY",label("C15982.00",1)=="LESS THAN ONCE A WEEK",
          label("C24629.00",1)=="YES",label("C27642.00",1)=="LESS THAN ONCE A WEEK",
          label("C19388.00",5)=="I TAUGHT MYSELF",label("C24788.00",9)=="MULTIPLE SELECTIONS")
cat("Independent R archive replay: 86938 exact references, 34 childhood items, 108 value labels, 52 support fields, 27 roster-family/wave checks; all matched. No respondent records.\n")
