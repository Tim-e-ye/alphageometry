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

## 2. Level 1 (`--mode=ddar`) on `translated_imo_2000_p1` (Complete 42-Step Olympiad Proof)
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
∠NAM = ∠NAM [06]
CM ∥ AB [07]
G_1C = G_1A [08]
∠CAN = ∠CAN [09]
G_2D = G_2B [10]
DM ∥ AB [11]
∠DBN = ∠DBN [12]
A,E,C are collinear [13]
E,B,D are collinear [14]
A,P,N are collinear [15]
D,C,P are collinear [16]
BN:QB = BN:QB [17]
D,Q,C are collinear [18]
Q,B,N are collinear [19]

 * Auxiliary Constructions:
: Points

 * Proof steps:
001. G_2N = G_2B [04] & G_2D = G_2B [10] ⇒  G_2 is the circumcenter of \Delta BND [20]
002. G_2 is the circumcenter of \Delta BND [20] & G_2B ⟂ BA [01] ⇒  ∠ABD = ∠BND [21]
003. G_2 is the circumcenter of \Delta BND [20] & G_2B ⟂ BA [01] ⇒  ∠ABN = ∠BDN [22]
004. CM ∥ AB [07] & DM ∥ AB [11] ⇒  MD ∥ MC [23]
005. MD ∥ MC [23] ⇒  D,M,C are collinear [24]
006. C,Q,D are collinear [18] & ∠BND = ∠ABD [21] & DM ∥ AB [11] & D,M,C are collinear [24] ⇒  ∠BND = ∠QDB [25]
007. C,Q,D are collinear [18] & Q,B,N are collinear [19] & ∠BDN = ∠ABN [22] & DM ∥ AB [11] & D,M,C are collinear [24] ⇒  ∠BDN = ∠DQB [26]
008. ∠BND = ∠QDB [25] & ∠BDN = ∠DQB [26] (Similar Triangles)⇒  BN:BD = BD:BQ [27]
009. G_2M = G_2B [02] & G_2D = G_2B [10] & G_2N = G_2B [04] ⇒  M,B,D,N are concyclic [28]
010. M,C,D are collinear [24] & ∠BND = ∠ABD [21] & DM ∥ AB [11] ⇒  ∠MDB = ∠BND [29]
011. M,B,D,N are concyclic [28] & ∠MDB = ∠BND [29] ⇒  MB = BD [30]
012. G_1M = G_1A [03] & G_1C = G_1A [08] ⇒  G_1 is the circumcenter of \Delta AMC [31]
013. G_1 is the circumcenter of \Delta AMC [31] & AG_1 ⟂ AB [00] ⇒  ∠BAM = ∠ACM [32]
014. A,E,C are collinear [13] & ∠BAM = ∠ACM [32] & CM ∥ AB [07] ⇒  ∠EAB = ∠BAM [33]
015. G_2M = G_2B [02] & G_2D = G_2B [10] ⇒  G_2 is the circumcenter of \Delta BMD [34]
016. G_2 is the circumcenter of \Delta BMD [34] & G_2B ⟂ BA [01] ⇒  ∠ABM = ∠BDM [35]
017. E,B,D are collinear [14] & ∠ABM = ∠BDM [35] & DM ∥ AB [11] ⇒  ∠EBA = ∠ABM [36]
018. ∠EAB = ∠BAM [33] & ∠EBA = ∠ABM [36] (Similar Triangles)⇒  BE = BM [37]
019. ∠EAB = ∠BAM [33] & ∠EBA = ∠ABM [36] (Similar Triangles)⇒  AE = AM [38]
020. BN:BD = BD:BQ [27] & MB = BD [30] & BE = BM [37] ⇒  BE:BN = BQ:BE [39]
021. E,B,D are collinear [14] & Q,B,N are collinear [19] & ∠DBN = ∠DBN [12] ⇒  ∠EBN = ∠EBQ [40]
022. BE:BN = BQ:BE [39] & ∠EBN = ∠EBQ [40] (Similar Triangles)⇒  EB:EN = QB:EQ [41]
023. M,B,D,N are concyclic [28] ⇒  ∠DMN = ∠DBN [42]
024. G_1N = G_1A [05] & G_1C = G_1A [08] & G_1M = G_1A [03] ⇒  A,M,C,N are concyclic [43]
025. A,M,C,N are concyclic [43] ⇒  ∠CAN = ∠CMN [44]
026. A,E,C are collinear [13] & E,B,D are collinear [14] & ∠DMN = ∠DBN [42] & DM ∥ AB [11] & ∠CAN = ∠CMN [44] & CM ∥ AB [07] ⇒  ∠EAN = ∠EBN [45]
027. ∠EAN = ∠EBN [45] ⇒  A,E,B,N are concyclic [46]
028. A,E,B,N are concyclic [46] ⇒  ∠ABE = ∠ANE [47]
029. A,E,B,N are concyclic [46] ⇒  ∠AEN = ∠ABN [48]
030. M,C,D are collinear [24] & D,Q,C are collinear [18] & P,A,N are collinear [15] & ∠ABE = ∠ANE [47] & E,B,D are collinear [14] & ∠ABM = ∠BDM [35] & DM ∥ AB [11] ⇒  ∠BMQ = ∠PNE [49]
031. G_1M = G_1A [03] & G_1N = G_1A [05] ⇒  G_1 is the circumcenter of \Delta AMN [50]
032. G_1 is the circumcenter of \Delta AMN [50] & AG_1 ⟂ AB [00] ⇒  ∠BAM = ∠ANM [51]
033. M,C,D are collinear [24] & D,C,P are collinear [16] & ∠BAM = ∠ANM [51] & DM ∥ AB [11] ⇒  ∠PMA = ∠ANM [52]
034. A,P,N are collinear [15] & ∠NAM = ∠NAM [06] ⇒  ∠PAM = ∠NAM [53]
035. ∠PMA = ∠ANM [52] & ∠PAM = ∠NAM [53] (Similar Triangles)⇒  AP:AM = AM:AN [54]
036. AP:AM = AM:AN [54] & AE = AM [38] ⇒  AP:AE = AE:AN [55]
037. A,E,C are collinear [13] & A,P,N are collinear [15] & ∠CAN = ∠CAN [09] ⇒  ∠EAN = ∠EAP [56]
038. AP:AE = AE:AN [55] & ∠EAN = ∠EAP [56] (Similar Triangles)⇒  ∠AEN = ∠EPA [57]
039. Q,B,N are collinear [19] & M,C,D are collinear [24] & D,Q,C are collinear [18] & A,P,N are collinear [15] & ∠AEN = ∠EPA [57] & A,E,C are collinear [13] & ∠AEN = ∠ABN [48] & DM ∥ AB [11] ⇒  ∠BQM = ∠NPE [58]
040. ∠BMQ = ∠PNE [49] & ∠BQM = ∠NPE [58] (Similar Triangles)⇒  BM:EN = BQ:EP [59]
041. EB:EN = QB:EQ [41] & BM:EN = BQ:EP [59] & BE = BM [37] ⇒  QB:EP = QB:EQ [60]
042. BN:QB = BN:QB [17] & QB:EP = QB:EQ [60] ⇒  EP = EQ
==========================
```
