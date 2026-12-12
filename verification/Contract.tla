---- MODULE Contract ----
\* sync: d30f9787240c3cb140a3f2bb6f2a9d71efe6b296
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:4@d30f978
\* anchor accepted: verification/model.k:4@d30f978
\* anchor post: verification/model.k:4@d30f978
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,4,6,8,9,12,13,16,18,20,24,26,28,31,32}
Observed == {1,4,6,8,9,12,13,16,18,20,24,26,28,31,32}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:4@d30f978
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
