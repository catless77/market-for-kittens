#!/usr/bin/env Rscript
# V-M01 candidate normalized-data audit. Base R only. No regression, no
# association between measured score magnitude and career outcome, no row export.
# Input mapping from the official raw files MUST be reviewed separately.

args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 3L || !args[3L] %in% c('--fixture', '--candidate-data')) {
  stop('Usage: Rscript --vanilla blind_audit.R INPUT_DIR NEW_OUTPUT_DIR --fixture|--candidate-data', call.=FALSE)
}
in_dir <- args[1L]; out_dir <- args[2L]; is_fixture <- args[3L] == '--fixture'
fail <- function(message) stop(message, call.=FALSE)
if (!dir.exists(in_dir) || file.exists(out_dir) || dir.exists(out_dir)) fail('Input directory missing or output already exists')
read_table <- function(file, fields) {
  p <- file.path(in_dir, file)
  if (!file.exists(p)) fail(paste('Required table missing:', file))
  tbl <- tryCatch(read.csv(p, colClasses='character', check.names=FALSE,
                           na.strings=c('', 'NA'), stringsAsFactors=FALSE),
                  error=function(e) fail(paste('Cannot parse:', file)))
  if (!identical(names(tbl), fields)) fail(paste('Unexpected schema:', file))
  tbl
}
key_ok <- function(v, label, missing=FALSE) {
  if ((!missing && anyNA(v)) || any(!is.na(v) & !grepl('^[A-Za-z0-9._-]+$', v))) fail(paste('Invalid key field:', label))
  v
}
integer_field <- function(v, label, lo, hi, missing=TRUE) {
  if ((!missing && anyNA(v)) || any(!is.na(v) & !grepl('^[0-9]+$', v))) fail(paste('Invalid integer field:', label))
  n <- suppressWarnings(as.integer(v))
  if (any(!is.na(v) & is.na(n)) || any(!is.na(n) & (n < lo | n > hi))) fail(paste('Out-of-range field:', label))
  n
}
unique_key <- function(tab, fields, label) {
  if (anyDuplicated(tab[fields])) fail(paste('Duplicate canonical key:', label))
}
people <- read_table('people.csv', c('child_id','mother_id','birth_year'))
assess <- read_table('assessments.csv', c('child_id','survey_year','age_months','backward_raw','forward_raw'))
waves <- read_table('waves.csv', c('child_id','survey_year','age_years','interviewed','job_roster_complete','confirmed_nonemployment','annual_income_observed'))
jobs <- read_table('jobs.csv', c('child_id','survey_year','job_record_id','employer_uid','occupation_frame','occupation_code','current_job','wage_observed'))
codes <- read_table('occupation_crosswalk.csv', c('occupation_frame','occupation_code','classification'))
if (!nrow(people)) fail('No people')
for (field in c('child_id','mother_id')) people[[field]] <- key_ok(people[[field]], paste('people',field))
people$birth_year <- integer_field(people$birth_year,'birth_year',1900,2020)
unique_key(people, 'child_id', 'people')
for (d in list(assess, waves, jobs)) {
  key_ok(d$child_id,'child_id')
  if (any(!d$child_id %in% people$child_id)) fail('Unmatched child in canonical table')
}
assess$survey_year <- integer_field(assess$survey_year,'assessment survey year',1986,2014,FALSE)
assess$age_months <- integer_field(assess$age_months,'assessment age',0,240)
assess$backward_raw <- integer_field(assess$backward_raw,'backward raw',0,14)
assess$forward_raw <- integer_field(assess$forward_raw,'forward raw',0,14)
if (any(assess$survey_year %% 2L != 0L)) fail('Unexpected child survey round')
unique_key(assess,c('child_id','survey_year'),'assessments')
waves$survey_year <- integer_field(waves$survey_year,'YA survey year',1994,2020,FALSE)
waves$age_years <- integer_field(waves$age_years,'YA age years',0,70)
if (any(waves$survey_year %% 2L != 0L)) fail('Unexpected YA survey round')
for (field in c('interviewed','job_roster_complete','confirmed_nonemployment','annual_income_observed')) {
  waves[[field]] <- integer_field(waves[[field]],field,0,1,field!='interviewed')
}
unique_key(waves,c('child_id','survey_year'),'waves')
if (any(waves$interviewed == 0L & !is.na(waves$job_roster_complete) & waves$job_roster_complete == 1L)) fail('Complete roster claimed at a noninterview')
jobs$survey_year <- integer_field(jobs$survey_year,'jobs survey year',1994,2020,FALSE)
jobs$job_record_id <- key_ok(jobs$job_record_id,'job_record_id')
jobs$employer_uid <- key_ok(jobs$employer_uid,'employer_uid',TRUE)
jobs$occupation_frame <- key_ok(jobs$occupation_frame,'occupation_frame',TRUE)
jobs$occupation_code <- key_ok(jobs$occupation_code,'occupation_code',TRUE)
jobs$current_job <- integer_field(jobs$current_job,'current_job',0,1)
jobs$wage_observed <- integer_field(jobs$wage_observed,'wage_observed',0,1)
unique_key(jobs,c('child_id','survey_year','job_record_id'),'jobs')
for (field in c('occupation_frame','occupation_code')) codes[[field]] <- key_ok(codes[[field]],field)
if (anyNA(codes$classification) || any(!codes$classification %in% c('IT_CORE','NON_IT','IT_ADJACENT','AMBIGUOUS'))) fail('Unknown crosswalk classification')
unique_key(codes,c('occupation_frame','occupation_code'),'crosswalk')
make_key <- function(a,b) paste(a,b,sep='|')
wave_key <- make_key(waves$child_id,waves$survey_year)
job_wave_key <- make_key(jobs$child_id,jobs$survey_year)
job_wave_index <- match(job_wave_key,wave_key)
if (anyNA(job_wave_index) || any(waves$interviewed[job_wave_index]!=1L)) fail('Job row linked to absent or noninterview wave')
map_index <- match(make_key(jobs$occupation_frame,jobs$occupation_code), make_key(codes$occupation_frame,codes$occupation_code))
class <- codes$classification[map_index]
class[is.na(jobs$occupation_frame)|is.na(jobs$occupation_code)|is.na(class)|class=='AMBIGUOUS'] <- 'UNKNOWN'
jobs$class <- class
# A missing code is not comparable to an observed non-IT occupation. A known
# IT job is positive even if another job is missing; a negative requires complete
# documented job roster and classifications (or documented nonemployment).
jobs_by_wave <- split(seq_len(nrow(jobs)), job_wave_index)
waves$recorded_state <- rep('UNKNOWN',nrow(waves))
waves$current_state <- rep('UNKNOWN',nrow(waves))
waves$it_frames <- rep('',nrow(waves))
for (i in seq_len(nrow(waves))) {
  if (waves$interviewed[i] != 1L) next
  ix <- jobs_by_wave[[as.character(i)]]
  jj <- jobs[ix,,drop=FALSE]
  has_it <- any(jj$class == 'IT_CORE')
  complete <- isTRUE(waves$job_roster_complete[i]==1L)
  nonemp <- isTRUE(waves$confirmed_nonemployment[i]==1L)
  if (has_it) {
    waves$recorded_state[i] <- 'IT'
    fr <- sort(unique(jj$occupation_frame[jj$class=='IT_CORE']))
    waves$it_frames[i] <- if (length(fr)==1L) fr else 'MULTIPLE'
  } else if (complete && ((nrow(jj)>0L && all(jj$class!='UNKNOWN')) || (nrow(jj)==0L && nonemp))) {
    waves$recorded_state[i] <- 'NO_RECORDED_IT'
  }
  cj <- jj[!is.na(jj$current_job) & jj$current_job==1L,,drop=FALSE]
  if (any(cj$class=='IT_CORE')) waves$current_state[i] <- 'IT'
  else if (complete && !anyNA(jj$current_job) &&
           ((nrow(cj)>0L && all(cj$class!='UNKNOWN')) || (nrow(cj)==0L && nonemp)))
    waves$current_state[i] <- 'NO_RECORDED_IT'
}
# Primary age window and fallback count; the fallback is NOT silently promoted.
valid_b <- !is.na(assess$backward_raw) & !is.na(assess$age_months)
base10 <- assess[valid_b & assess$age_months>=120L & assess$age_months<=143L,,drop=FALSE]
base7 <- assess[valid_b & assess$age_months>=84L & assess$age_months<=143L,,drop=FALSE]
base10 <- base10[order(base10$child_id,base10$survey_year),,drop=FALSE]
base10 <- base10[!duplicated(base10$child_id),,drop=FALSE]
birth_ok <- people$child_id[!is.na(people$birth_year) & people$birth_year>=1986L]
base_ids <- intersect(birth_ok,base10$child_id)
pre18_ids <- unique(waves$child_id[waves$recorded_state=='IT' & !is.na(waves$age_years) & waves$age_years<18L])
eligible_ids <- setdiff(base_ids,pre18_ids)
primary_wave <- waves$interviewed==1L & waves$survey_year>=2004L & !is.na(waves$age_years) & waves$age_years>=18L & waves$age_years<=25L & waves$child_id %in% eligible_ids
follow_ids <- unique(waves$child_id[primary_wave])
observed_ids <- unique(waves$child_id[primary_wave & waves$recorded_state!='UNKNOWN'])
first <- function(agemax) {
  hit <- waves$interviewed==1L & waves$survey_year>=2004L & !is.na(waves$age_years) & waves$age_years>=18L & waves$age_years<=agemax & waves$child_id %in% eligible_ids & waves$recorded_state=='IT'
  t <- waves[hit,,drop=FALSE]
  t <- t[order(t$child_id,t$survey_year),,drop=FALSE]
  t[!duplicated(t$child_id),,drop=FALSE]
}
event24 <- first(24L); event25 <- first(25L); event30 <- first(30L)
# Provisional family-level split independent of IQ/span magnitude and outcome.
# The split is not frozen until after real source mapping and M02 protocol review.
family <- people$mother_id[match(follow_ids, people$child_id)]
fams <- sort(unique(family))
set.seed(20261229)
nhold <- if(length(fams)>=2L) max(1L,floor(length(fams)*0.25)) else 0L
held <- if(nhold>0L) sample(fams,nhold) else character()
held_ids <- follow_ids[family %in% held]
# Persistence at the next actual interviewed wave, not continuity of the job.
next_status <- character(nrow(event25))
for (i in seq_len(nrow(event25))) {
  future <- waves[waves$child_id==event25$child_id[i] & waves$interviewed==1L & waves$survey_year>event25$survey_year[i],,drop=FALSE]
  if (!nrow(future)) next_status[i] <- 'NO_LATER_INTERVIEW'
  else next_status[i] <- future$current_state[which.min(future$survey_year)]
}
metric <- function(name,n) data.frame(metric=name,count=as.integer(n),stringsAsFactors=FALSE)
metrics <- do.call(rbind,list(
  metric('people_total',nrow(people)), metric('families_total',length(unique(people$mother_id))),
  metric('birth_year_missing',sum(is.na(people$birth_year))),metric('birth_1986_plus',length(birth_ok)),
  metric('people_valid_backward_age_10_11',nrow(base10)),metric('people_valid_backward_age_7_11_fallback_only',length(setdiff(unique(base7$child_id),base10$child_id))),
  metric('primary_birth_and_baseline_eligible',length(base_ids)),
  metric('primary_baseline_with_valid_forward_same_wave',sum(base10$child_id %in% base_ids & !is.na(base10$forward_raw))),
  metric('known_pre18_recorded_it_excluded',length(intersect(base_ids,pre18_ids))),metric('eligible_after_known_pre18_exclusion',length(eligible_ids)),
  metric('primary_eligible_with_interview_age_18_25_post2004',length(follow_ids)),
  metric('primary_eligible_with_classifiable_occupation_wave',length(observed_ids)),
  metric('interviewed_primary_waves',sum(primary_wave)),
  metric('primary_unknown_recorded_occupation_waves',sum(primary_wave & waves$recorded_state=='UNKNOWN')),
  metric('primary_no_recorded_it_waves',sum(primary_wave & waves$recorded_state=='NO_RECORDED_IT')),
  metric('all_job_records',nrow(jobs)),metric('all_job_records_unclassified',sum(jobs$class=='UNKNOWN')),
  metric('all_distinct_person_employer_ids',nrow(unique(jobs[!is.na(jobs$employer_uid),c('child_id','employer_uid')]))),
  metric('primary_first_observed_it_to_age24',nrow(event24)),metric('primary_first_observed_it_to_age25_inclusive',nrow(event25)),
  metric('secondary_first_observed_it_to_age30_inclusive',nrow(event30)),
  metric('all_eligible_it_waves_unknown_age',sum(waves$child_id %in% eligible_ids & waves$recorded_state=='IT' & is.na(waves$age_years))),
  metric('primary_followup_families',length(fams)),metric('provisional_holdout_families',length(held)),
  metric('provisional_holdout_people',length(held_ids)),metric('provisional_holdout_first_it_events',sum(event25$child_id %in% held_ids)),
  metric('first_it_no_later_interview',sum(next_status=='NO_LATER_INTERVIEW')),
  metric('first_it_next_interview_current_unknown',sum(next_status=='UNKNOWN')),
  metric('first_it_next_interview_current_it',sum(next_status=='IT')),
  metric('first_it_next_interview_current_not_it',sum(next_status=='NO_RECORDED_IT')),
  metric('primary_waves_annual_income_observed',sum(primary_wave & !is.na(waves$annual_income_observed) & waves$annual_income_observed==1L)),
  metric('primary_job_records_wage_observed',sum(primary_wave[job_wave_index] & !is.na(jobs$wage_observed) & jobs$wage_observed==1L))
))
# No cross-tabulation of score magnitude with any career outcome is generated.
score <- data.frame(backward_raw=0:14,count=as.integer(tabulate(base10$backward_raw[base10$child_id %in% base_ids]+1L,nbins=15L)))
if (nrow(event25)) {
  eb <- aggregate(list(count=rep(1L,nrow(event25))),by=list(survey_year=event25$survey_year,age_years=event25$age_years,frame=event25$it_frames),FUN=sum)
} else eb <- data.frame(survey_year=integer(),age_years=integer(),frame=character(),count=integer())
planner <- if (nrow(event25)>=100L && sum(event25$child_id %in% held_ids)>=25L) 'PROVISIONAL_EVENT_GUARD_MET_PRECISION_AND_MAPPING_REVIEW_REQUIRED' else 'PROVISIONAL_EVENT_GUARD_NOT_MET'
if(!dir.create(out_dir,recursive=FALSE,mode='0700')) fail('Cannot create fresh output directory')
write.table(metrics,file.path(out_dir,'counts.tsv'),sep='\t',quote=FALSE,row.names=FALSE)
write.table(score,file.path(out_dir,'baseline_span_marginal.tsv'),sep='\t',quote=FALSE,row.names=FALSE)
write.table(eb,file.path(out_dir,'first_events_by_frame_age.tsv'),sep='\t',quote=FALSE,row.names=FALSE)
writeLines(c(if (is_fixture) 'SYNTHETIC_FIXTURE_ONLY' else 'CANDIDATE_DATA_BLIND_AUDIT_MAPPING_UNVERIFIED',
             planner,'NO_SCORE_OUTCOME_ASSOCIATION_FITTED','NO_PERSON_LEVEL_ROWS_EXPORTED',
             'AGES_AT_INTERVIEW_NOT_PRECISE_JOB_ENTRY_DATES','PRIVATE_AGGREGATES_REQUIRE_DISCLOSURE_REVIEW_BEFORE_PUBLICATION'),file.path(out_dir,'STATUS.txt'))
cat(if (is_fixture) 'SYNTHETIC_FIXTURE_ONLY: ' else 'CANDIDATE_DATA_ONLY: ',planner,'\n',sep='')
