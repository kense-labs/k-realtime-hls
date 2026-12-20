---- MODULE Contract ----
\* sync: 2163e67633528e008b4001b59311052d8f91a79c
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@2163e67
\* anchor accepted: verification/model.k:5@2163e67
\* anchor post: verification/model.k:5@2163e67
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2}
Observed == {1,2}
PostOK == {1,2,3,4,5,6}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@2163e67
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
