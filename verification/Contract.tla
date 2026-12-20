---- MODULE Contract ----
\* sync: c34e712aad45ebb23d79cf36c852a5f13ee77392
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@c34e712
\* anchor accepted: verification/model.k:5@c34e712
\* anchor post: verification/model.k:5@c34e712
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2}
Observed == {1,2}
PostOK == {1,2,3,4,5,6}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@c34e712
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
