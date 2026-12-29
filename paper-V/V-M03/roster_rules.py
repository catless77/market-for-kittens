"""Conservative NLSY97 reported-current roster observation, not true lifetime entry."""
from collections import Counter
ABSENT=(-4,-5,None)
def classify(slots,main,codes,core):
    """slots map roster position to (uid,current,census2002 code).
    Only positive unique employer/current/core witnesses. Unknown never negative.
    CV_MAINJOB_FLG is current OR most recent, never automatically current.
    """
    actual={j:(u,f,c) for j,(u,f,c) in slots.items() if u is not None and u>0}
    freq=Counter(u for u,f,c in actual.values())
    dup=any(n>1 for n in freq.values())
    orphan=any(u not in ABSENT or f not in ABSENT or c not in ABSENT for j,(u,f,c) in slots.items() if j not in actual)
    active={j:(u,f,c) for j,(u,f,c) in actual.items() if f==1}
    flags_ok=all(f in (0,1) for u,f,c in actual.values())
    main_valid=main in actual
    main_conflict=(main not in ABSENT and not main_valid) or bool(active and main_valid and actual[main][1]!=1)
    historical=any(freq[u]==1 and c in core for u,f,c in actual.values())
    positive=any(freq[u]==1 and c in core for u,f,c in active.values())
    if positive:state='CURRENT_CORE_DETECTED'
    elif actual and not dup and not orphan and not main_conflict and flags_ok:
        if active and all(c in codes and c not in core for u,f,c in active.values()):
            state='CURRENT_ALL_REPORTED_NONCORE'
        elif not active:state='NO_CURRENT_RECORDED_ROSTER_JOB'
        else:state='UNKNOWN'
    else:state='UNKNOWN'
    if main_valid and freq[actual[main][0]]==1 and actual[main][1]==1 and actual[main][2] in codes:
        mainstate='MAIN_CURRENT_CORE' if actual[main][2] in core else 'MAIN_CURRENT_NONCORE'
    elif state=='NO_CURRENT_RECORDED_ROSTER_JOB':mainstate='MAIN_NO_CURRENT'
    else:mainstate='MAIN_UNKNOWN'
    return dict(state=state,mainstate=mainstate,historical=historical,current_positive=positive,duplicate=dup,orphan=orphan,
                main_conflict=main_conflict,main_valid=main_valid,roster_n=len(actual),active_n=len(active),flags_ok=flags_ok,
                unlisted_active=sum(c is not None and c>=0 and c not in codes for u,f,c in active.values()),
                unknown_active=sum(c not in codes for u,f,c in active.values()))
