---- MODULE Contract ----
\* sync: 4eb0f0e3e079cd34cb3aedfcfcd717574f0659f2
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@4eb0f0e
\* anchor accepted: verification/model.k:5@4eb0f0e
\* anchor post: verification/model.k:5@4eb0f0e
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2}
Observed == {1,2}
PostOK == {1,2,3,4,5,6}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@4eb0f0e
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
