# Named manuscript location contract, independent of generator definitions. M20 extends it to the response premises.
# Args: source .tex, optional Ghostscript txtwrite output for final built PDF.
args <- commandArgs(TRUE); tex <- if(length(args)) args[1] else "paper.tex"
must <- function(ok,id) if(!isTRUE(ok)) stop(paste0(id,": failed"),call.=FALSE)
literal <- function(s,q) grepl(q,s,fixed=TRUE)
lines <- readLines(tex,warn=FALSE,encoding="UTF-8")
abstract <- lines[startsWith(lines,"\\noindent\\textbf{Results.}")]
must(length(abstract)==1L && literal(abstract,"reduces the continuous lower bound from \\SurveyResponseLo{} to \\EligibleResponseLo{}"),"M19_ABSTRACT_RESPONSE_ROLE")
must(literal(abstract,"Under the two compatible display procedures studied, with perfect reporting, full eligible-frame coverage and at least 80\\% eligible item response, allowing up to 10\\% ineligible response records reduces the continuous lower bound from"),"M20_ABSTRACT_PREMISE_ROLE")
must(literal(abstract,"bound treated success at \\AuditedLower{}--\\AuditedUpper{}"),"M19_ABSTRACT_OUTCOME_ROLE")
must(literal(abstract,"nearest rounding with ties upward, but compatible under truncation or downward tie-breaking"),"M19_ABSTRACT_TIE_ROLE")
att <- grep("\\label{tab:att}",lines,fixed=TRUE)
must(length(att)==1L,"M19_ATT_TABLE_ROLE")
en <- which(seq_along(lines)>att & lines=="\\end{table}")[1]
actual <- trimws(lines[(att+1):en]); actual<-actual[grepl("&",actual,fixed=TRUE)]
expected <- c("Untreated restriction & Capture floor & Lower & Upper\\\\",
"Unrestricted & 100\\% & $\\AttNoRestrictionLo$ & $\\AttNoRestrictionHi$\\\\",
"Baseline 35--45\\% & 100\\% & $\\AttBaselineFortyLo$ & $\\AttBaselineFortyHi$\\\\",
"Baseline 55--65\\% & 100\\% & $\\AttBaselineSixtyLo$ & $\\AttBaselineSixtyHi$\\\\",
"Baseline 55--65\\% & 80\\% & $\\AttIncompleteLo$ & $\\AttIncompleteHi$\\\\",
"Monotone response only & 100\\% & $\\AttMonotoneLo$ & $\\AttMonotoneHi$\\\\",
"Positive selection; comparison rate 60\\% & 100\\% & $\\AttSelectionLo$ & $\\AttSelectionHi$\\\\")
must(identical(actual,expected),"M19_ATT_TABLE_ROLE")
cat("PASS: named abstract and six ordered ATT source row bindings\n")
if(length(args)>1) {
 p <- paste(iconv(readLines(args[2],warn=FALSE,encoding="UTF-8"),from="UTF-8",to="UTF-8",sub="?"),collapse="\n")
 # Normalize line/column spacing, dash codepoints, and only the ASCII text
 # relevant to the named locations; do not pretend to parse mathematical glyphs.
 p <- gsub("[[:space:]]+","",p)
 p <- gsub("[−–—]","-",p)
 start <- regexpr("Results.",p,fixed=TRUE)[1]; end <- regexpr("Conclusion.",p,fixed=TRUE)[1]
 must(start>0 && end>start,"M19_PDF_ABSTRACT_ROLE")
 a <- substr(p,start,end-1)
 must(literal(a,"reducesthecontinuouslowerboundfrom52.92%to49.91%"),"M19_PDF_RESPONSE_ROLE")
 must(literal(a,"Underthetwocompatibledisplayproceduresstudied,withperfectreporting,fulleligible-framecoverageandatleast80%eligibleitemresponse,allowingupto10%ineligibleresponserecordsreducesthecontinuouslowerboundfrom"),"M20_PDF_PREMISE_ROLE")
 must(literal(a,"boundtreatedsuccessat52.04%-62.04%"),"M19_PDF_OUTCOME_ROLE")
 must(literal(a,"nearestroundingwithtiesupward,butcompatibleundertruncationordownwardtie-breaking"),"M19_PDF_TIE_ROLE")
 t <- regexpr("ConditionalATTenvelopes",p,fixed=TRUE)[1]
 must(t>0,"M19_PDF_ATT_TABLE_ROLE")
 # Scope to the actually rendered table; ensure all rows and order, not
 # merely that these correctly calculated numbers appear somewhere.
 tab <- substr(p,t,t+1800)
 expected_pdf <- c("Unrestricted100%-47.96+52.04","Baseline35-45%100%+7.04+17.04",
 "Baseline55-65%100%-12.96-2.96","Baseline55-65%80%-12.96+10.04",
 "Monotoneresponseonly100%+0.00+52.04","Positiveselection;comparisonrate60%100%-47.96-7.96")
 loc <- vapply(expected_pdf,function(x) regexpr(x,tab,fixed=TRUE)[1],integer(1))
 must(all(loc>0)&&all(diff(loc)>0),"M19_PDF_ATT_TABLE_ROLE")
 cat("PASS: final PDF text correspondence for named abstract and six ordered ATT rows\n")
}
