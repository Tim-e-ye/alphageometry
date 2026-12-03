# AlphaGeometry AutoDL Verification Log (`pro-7927c9c9be99`)

## 1. Level 1 (`--mode=ddar`) vs Level 2 (`--mode=alphageometry`) on `orthocenter`

### Level 1 (`--mode=ddar` Pure Symbolic Baseline)
```text
graph.py:498] orthocenter
graph.py:499] a b c = triangle; h = on_tline b a c, on_tline c a b ? perp a h b c
ddar.py:60] Depth 1/1000 time = 0.0035789012908935547
ddar.py:60] Depth 2/1000 time = 0.002954721450805664
alphageometry.py:221] DD+AR failed to solve the problem.
```

### Level 2 (`--mode=alphageometry` 151M LM + `DD+AR`)
```text
checkpoints.py:429] Restoring checkpoint from /root/alphageometry/ag_ckpt_vocab/checkpoint_10999999

==========================
 * From theorem premises:
A B C D : Points
BD ⟂ AC [00]
CD ⟂ AB [01]

 * Auxiliary Constructions:
E : Points
D,E,B are collinear [02]
A,E,C are collinear [03]

 * Proof steps:
001. D,E,B are collinear [02] & A,E,C are collinear [03] & BD ⟂ AC [00] ⇒  ∠DEC = ∠AEB [04]
002. D,E,B are collinear [02] & A,E,C are collinear [03] & BD ⟂ AC [00] ⇒  ∠DEA = ∠CEB [05]
003. A,E,C are collinear [03] & D,E,B are collinear [02] & AC ⟂ BD [00] ⇒  AE ⟂ DE [06]
004. AE ⟂ DE [06] & CD ⟂ AB [01] ⇒  ∠(AE-DC) = ∠(DE-AB) [07]
005. A,E,C are collinear [03] & D,E,B are collinear [02] & ∠(AE-DC) = ∠(DE-AB) [07] ⇒  ∠DCE = ∠ABE [08]
006. ∠DEC = ∠AEB [04] & ∠DCE = ∠ABE [08] (Similar Triangles)⇒  DE:AE = EC:EB [09]
007. DE:AE = EC:EB [09] & ∠DEA = ∠CEB [05] (Similar Triangles)⇒  ∠DAE = ∠CBE [10]
008. DE:AE = EC:EB [09] & ∠DEA = ∠CEB [05] (Similar Triangles)⇒  ∠EDA = ∠ECB [11]
009. ∠DAE = ∠CBE [10] & A,E,C are collinear [03] & D,E,B are collinear [02] & ∠EDA = ∠ECB [11] ⇒  AD ⟂ BC
==========================
```

## 2. Level 1 (`--mode=ddar`) on `translated_imo_2000_p1` (42-Step Olympiad Proof)
```text
==========================
 * From theorem premises:
A B G1 G2 M N C D E P Q : Points
AG_1 ⟂ AB [00]
BA ⟂ G_2B [01]
G_2M = G_2B [02]
G_1M = G_1A [03]
G_2N = G_2B [04]
G_1N = G_1A [05]
...
040. ∠BMQ = ∠PNE [49] & ∠BQM = ∠NPE [58] (Similar Triangles)⇒  BM:EN = BQ:EP [59]
041. EB:EN = QB:EQ [41] & BM:EN = BQ:EP [59] & BE = BM [37] ⇒  QB:EP = QB:EQ [60]
042. BN:QB = BN:QB [17] & QB:EP = QB:EQ [60] ⇒  EP = EQ
==========================
```
