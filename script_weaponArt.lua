-- Native light maps: top-left offset followed by rows of brightness adjustments.
-- A dot keeps the original pixel. Uppercase adds light; lowercase deepens shade.
-- Full RGBA drawings give canvas size, offset and native pixel rows.
-- Springfield PNGs are native-size reductions of tools/soldierViewer/artwork/springfield.svg.
local sprites = {
    side_1917 = { 6, 41, light = [[
..AA....................................................aAa.a
.ACA.........................a..........................acdD
.AdA......a.................aDBBaaaaaaaaBBBBDDDFFFH.....FHHHHFF.AA
AAHAAAAIDIIIIIIIIICBA.abccccDDEAAAABDEEEDDCDCBA..aIIIIIIIAAIEIHAAA
AadedCCHfIIEEEEEDDCBBAa.abbcDACBBBBBAA...CBCDDBCCBHHIIIBaabHCHFAAA
AAAAAAABdDDCDCDDDCBA.bccddddBBCBDCCCBBCCCCDCCCBBBAAAAA..aabDBBB.C
.......adaa..aBBA..abcbcddddaaEDDCCB..............BCDa.bbddaAbddaa....................aa
.......aaaaaaaaaaaaaaaaaaaaaaaABBaa.aaaaaaaaaaaaaaaa.cddddddbaddddaaaaaaaaaaaaaaaaaaaaaa
.............................a.aaabbcAc..aabbbcccccdddddeedCadeeeeccbbaa..ABBBCCCDDDDDaa
....................................aaaaaaaaaaa...aaaaaaBaaaaaaffedccbbABBCCCDDDDDEEEDaa
........................................................ACa....aaaeecaa...ACDDDDDEEEEEaa
.........................................................BAa...aaaaeedccaa.BCCCDDDDCCDaa
..........................................................Caaaaaa...eeddccaa.BBCDDEEDDaa
..........................................................ACCCDa...a.edddbbba.BBB.BCBCaa
....................................................................aaaBdccba.AABa..ABaa
.......................................................................aa.Cbbaa.Abba.Baa
.........................................................................aaaBDa.Acbaaaaa
............................................................................aaaC.Abbabaa
...............................................................................aa.cbbbaa
.................................................................................aaaBAaa
....................................................................................aaaa
......................................................................................aa
]] },
    side_bar = { 12, 41, light = [[
......AA
......AB.............................................AAABA
AAAAAA..AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA....A
A.AC.ccbeffgfg.CahghhhhhghhgghggfgfeddaBa.....CCCCCCCCCD..A
AAAAAAAAAAAAA.De..AAAA.....................BCEFAAAAAGHHGF..A
.............AHdAAAAAAAAAAA..CbaBCCBACB.ac.CEGFEBdBIIIIIHAAAA..............AAA
.............AICIHEadgfef..CED.ACDCA.CDCAb.CCEEAAAAAGHHGE....AAAAAAAAAAAAAAA.AA
.............ADHAAAAAAAAAAAAABbaAB...AB.bd.C....CCCCCCCDC.....aBBCCCCDDCCCBBACA
..............AA.............Adb.Aa...Abce....................aACCDCDCCCBA.abCA
..............................dcb.a.aaacde..A.a.D........AA...aaAABBCBBCBA.AbA
.............................AAAAAAAAAAAAAA.d.aAHAAB.A.A..AA..aaa..aA.A.A..abB
...........................................Ae.bAGB.AAAAA....AAAAA.AbabaaabaacA
...........................................Af.fABA...............AA.accbbccbbA
...........................................Af.fAfA.................AAAaccddcbA
...........................................AgAhcfA...................AAAaddd.A
...........................................AfAggfA.....................AA.ceB
...........................................AfDfffA.......................AAAB
...........................................AefefeA.........................AA
...........................................AAAAAAA
]] },
    side_boysRifle = { 1, 28, light = [[
...................................................................cd
.................................................................acad
...............................................................abbbbc
..............................................................bcb..ac
............................................................bdccaAB.b
............................................................cba.ACCAaa
............................................................b.BcACCBaa
............................................................aACdACCBab
............................................................aACfACCBab
............................................................aa.f.BBAbc......................ba
.............................................................aAgB.AaAd......................aa...a
.............................................................eecedddeeg.....................CC...bb
dbb.......................................................b.cddddddddddf....................BB.ABac
baAA.CB...............................................bfdfEeDFFFFDDAAddcd...................BCCCBAb
aCCaCc.Cefffffeeeddddccbba.ba.ABCeeddccba.ABBCBB.CBDDFGEAeACHIIIIGGFDDaadC..................C...CA
ACDeABCCeffA...AABBCFFGGHHHGHHHIGGHGGFGFGEFEDAADAA.ADEFCedEGEIIIHHFFFDDBBB.................aCA.aC
AAAfcbccffffaaaa..ABCDDEEFABCDEDEEDEFDECDEDCC.ACAAbfBCBcegdD.DDDDBBBBBBBbaA.a......aCCAACCCDCa..C
AACgf.ddgggggggggggffffeedceedcbgffeeddcbaABCCCAbCdcbaBddfeA.bbbbbbbbbbbbaA.abbcabbACCCCCCCD.C.AA
.CCheabb..........................................eedc.bbdcbaaaa...AAA....A.abb.abbAABCCCCC.cb.A
baB...............................................fdcbba..ABa..ABBCCCCCBBA.aabbcaab..BACCCCeeb.C
baa...............................................abff.abccdbbbdccba.feeddedcbacbaA.a.ACCCCegdBD
..................................................bcdcdabccabbbadcba.ceeddcdcbacbaAabaABBACdgdCC
..................................................caAfdabccabbbadcba.feeddcdcbacbaAabbAAAAAegeCB
..................................................effeefgdeeeeeeefffefeee.bcdcbbaa.bcb.AAABeggA
........................................................abc............egAACc......acb....BeegBb
........................................................A.b..........B.gdbcab.............cegh.ca
........................................................CA...........AC.AAada............abdg.dd
.......................................................BCA..............aB...............cade.b
.......................................................BC...............ACA..............bcba
......................................................bbA...............BCC............BB
......................................................cec...............DBd............ACBA
......................................................bda...............DBA..........ba.CD
......................................................ab..................b..........bbaD
.....................................................AAa...............abb............BaA
.....................................................CB...............acda............CC
....................................................ACC................bec.............A
....................................................CBB.................a
....................................................CB
...................................................BBD
...................................................CAA
...................................................CB
.................................................bABD
................................................bbBCA
]] },
    side_bren = { 0, 23, light = [[
.......................................................AAA
......................................................A...A
......................................................A.a
.....................................................Aaa...A
....................................................A.aBBA..A
....................................................A.aBBA..A
....................................................Ab.aA.B.A
....................................................A.c..aba.A
.....................................................Aabacca.A
......................................................A.ABBB..A
......................................................ACBHHHCAA
...................................................A...CIIIIICA
...........................................AAAABAADBA..AEAHHEAB
............................................BDaADAAA...A.CDcb
.........................................AA.bAAAA.......ABCedaaAA
..........AB.............................A.A............Ba.ddB.AA
..........AB.............................A.A............aa.ddB.AA
AAAAAAA...AAB............AA.............Bc........AAAAAA.......AAA...A......A
Agd.bb.AAAACCBAAAAAAAAAAAGEAAAAAAAAAAAA....AAAAAAAAEIAHHHIHHGGGGEDAACAAAAAAAA
Age.bb.gfedbAFGHIHIIIHHhIHDABA.DB.cdfgf.Cf.ebCDEEHBIDBFGIBBBBBABBGAFCCgA....A
Aa..AA.........AAAAAAAAAADdA.....................AGAAAAAAGFDDDAFDDADB.dCcg.f.AAA...AAAABA
AAAAAAAAAAAAAAAAAAAAAAA..ff.......................A......cdddddCCC.aa.dacg.f.AAA...A.aa.A
.......................A.ee..........fffddddddfe.ef..eggB........ff.AcACgg.f.bADDCCDAAAADCCAAAA
........................AAA...A.ACAaa.bfffffffd.....................aea....f.ddcba.ABCCCBA..aaA
...........................AAA......A...............a......................f.eddcb..ABCCCBB..A
...........................AB.......AAAAAAAAAAAAAAA.a........................BAcddba.a.AAAC..A
...........................AB.......AAAAAAAAAAAAAAA.a.AAAAAAA............AAAABacddcbbba...A..A
...........................B.A.....................AA.........AAA...acAA......AAABCA..abbbB..A
..........................A..A......................A.........AAAAA..da............AAB.AccB.AA
..........................A.aA...................................AAAAbB..............AA.bda.AA
..........................AB.A.....................................A.cBA...............AAC.aAA
..........................Aa.A.....................................AacaA.................A..AA
..........................Ab.A.....................................AbdaA.................AAAAA
..........................A..A.....................................AaecA...................A
..........................BAAAA.....................................BaaA
.........................ABA.AA
.........................AAA.AA
.........................AAA.AA
.........................AA..AA
.........................AA..A.A
.........................AA.AAAAA
.......................AA.AA
.......................A...A
.......................AAAAA
]] },
    side_chauchat = { 1, 37, light = [[
.........AA............................................AAAA
AA.......AA........................................AAAAaBAA
AhAAA....AA........................................AdedcABA
AfgggAA..AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA.fdddAA.AAAAAAAAAAAAAAAAAAAAAAAAAAA..AAA
Affhh..AA.CCEFEGFHIHHHIGGHHGGFFEECChh.CBBBBAA.aabbc.eeccAA.dddddddd.h.ecbdddccbbaa....AA.hA
AfheggfdA.CEFHIIIIIIIIIIBIIIIIHHGDCgf.CCBBBAA.aabbc........ddddeeed.f.ccbbadccbbba..A.hhfgA
Afegfhgdb.CCEFEGFHIHHHFGGGAGGAFD.CChh.CBBBBAA.aBBAA.BBBA..aabbccccd.h.ccbbadccbbba..A.hh.fA
AghgAAAAAAAAAAAAAAAAAAAAAAAAA......hh.CBBBBACCDDFFHIIHIHHHFFDCCcccd.h.ccbbadccbbba.........AAAA
AhAA.........................AB.a.....AA.aBACBEGHIIIIIIIIIIIIHFDDCA...CeedcbcbaABCa.CCCCCCCCCCA
AA...........................Ac..abaBBAA.abA..BADFFGGHHIHHGGEFDBB.ABBa.CddcbcbaAB...DDDDDBCCCBA
.............................Ab..aa.aACBBAAabb.abA.abcBcbaa.ba.ba.BBBBea.ccdcbaAB.a.DDDDC..A.aA
.............................AA..aa.BBAA.abbcdbbccddddddccbadcbba.AABB...AAba.AABBCCCBCCA.aaaaA
...............................AAAA.aCabcbccA...AaABCeCa..gh.A.A.A.bcAbA...AAdc.ABCDBBCB.aaaaaA
...................................AaB.bdbcdA...AaABCeC......A.A.A..d..A.....AAcba.AAAAAaaaaa.A
...................................A.BACdbdd.AAA.aABdBB...BbbB.AAA..ca.A.......AAbaA.Aaaaaa...A
......................................A.CbcdddABABDaCAB.A.B..B.....AbAaA.........AA..A.aaa....A
....................................A..abCcaaDGGIIHHGE.A..Ba.B.....Acaa.A..........AAA.aaa....A
.....................................A.ab.BDEGHIIIIIHAA..Cbba.C....AbabaA............AAaa...a.A
......................................A.cabc.DFAHHIHC.A..Baa.AB....AbaaaA..............AA...a.A
.......................................A.dbcdcba.Ba.AA...BabbaB.....Aaa..................A....A
........................................A..cdeddcb.A.....CaabaC.....Ab...A.................A..A
.........................................AAAAAAAAAA.......CAAC......AaAAAA...................AA
]] },
    side_fg42 = { 21, 36, light = [[
.AAA............................................AAA
.AcA............................................AfA...............AAAAAAAA
.AfA............................................AhA...............ADBCCCEA
.AgA..................AAAAAAAAAAAAAAAAAA........Ah...............AADDDCCDA
A.h.AAAAAAAAAAAAAAAAAA.ffffffffffffffffBAAAAAAAA.eAA............AADDDDCCEA
A.h..Aacddefefgffghghh.eE....addeF...aeDCfffffffCCC.AAAAAAAAAAA.ECEDDDDCEA
A.g.AAAAA......AAAAA...dcddddeeeeeeeeffBCdddddddddd.ACCCCCDDDDDDDDDDCDDCCA
A.eA.....A..DDFFFFFDD.AdddddddddddddeeeAE.DDFFFFFD.ABDDDDDDEEEEEDDCCCCDCCA
A.e.AAAAAADFFIIIIIIIFFAdddddddddddddeff.FDFFIIIIIFFA.BCBCCCDCDCDCCBBBBBBAA
A..AhhgfdA.DDFFFFFFFD.Addddddddddddc....AAAAAAAAAE.AB.AAABBBBBBBABAAABAB.A
AAAAAAAAA.dddddddddddd.dcccddddddddb.BdgdeegeabAC.d.Ba..AAAAABAB.A.a.AAA.A
.........AAAAAAAAAAAAA.dccdddddddddb.....ccAAccccdf.AAAAAAAAAAAA........AA
......................AAAAAAAAAAAAAAAAAAACCCCCCCCCCA............AAAACaaaAA
..........................................AacabecA..................AAbaAA
..........................................AbgdgdaaA.................ABaccA
...........................................BBAACfdBA.................AAb.A
................................................B...A..................AAA
..................................................Ba.A
................................................AaBa.A
................................................ABB.A
.................................................ABA
]] },
    side_g33 = { 14, 39, light = [[
....................................a
.....a...............................a............AAA
.....a..........a....................a............AhA.......aa
......a........aa....................aa...........Aa..........a
.AA...aa.......a................A...AABAA....ADFFDAAAAA........a..a
Aaa....BBAAAAABBA...b..A..ddddcAB...adfebbACFBGHHIIHHGAA........a.a
.......EEAFDDFHGA...g.BCAa....BBBBB..........AAGAHAAA..A........aaa
A.....AGHAHHHIIIHFD.h...aA...AaA.baa..AAAA..AcaCACCAAabbbAA..AAaaAAAAaAAAAA
..........FEEFHFDDa.h.cbbbaaabaaa.aaabba.....aAA..AAAcbbAAb.cAAAAA.aaABbbAAbaA
..........AAAAABAAABAAdddcddccccccAaaaacbb...AdbcdccAAAAbcAbAAc.aABBABaABBBAAAA
...............a..a...AAAAAAAAAAAAAAABAAAAAAAAAA...a...cccAbAcA..aBCBBbbBBBAAAA
..............a...a.............................A......AacAAAd.a.cAbhAbCBBAAAAA
..............a..aa..............................AA.A...A.cAAebbaabbbaba..aAAAA
.................a........................................AbBAcbcaaacbbbbcbbbbA
................................................................aacaabcccccbcca
...................................................................Aaccccdcccca
......................................................................aAdcccdca
.........................................................................A.ddAa
............................................................................BA
]] },
    side_g43 = { 9, 39, light = [[
ACCA....................................A
AAAA...............................AAAA.AA....AA
ACACA........ABAFFFFFEEEEEEEFFFFFFC..ad......AABA.........A
AgbbA.......AC.AaFBEEBDDCCAabcddefBA......AAA..A.AAAAAAAAAA
A....AAAAAAA...AA....FFFFFFEEEDEEDFA.CCABAaDBAA.ADEaa..CBAA
AAAAAAAAAAAAAGA..aedcCCCBBCDDDDCCDDDEAAAAAAEEDDDEEAAAAAAAAA
............AEAADdgggggggggfffffffeddeEC.ddbbbaa..DBBAAAAABCA
..............AADEBABdedgggffffffffeeeFBDcbdccccbbaaa..A..AABA.AAAAAAAAA
..................AAAAAAAABDDDABbcceffcCeedeedddddbba.AAABAAAEDDCAADEDFFEECAAAAA
..............................AAAAAAAADDDABB.bbcdddddcccbccb.BBBBBD..EBBBAA..CCAA
........................................AAABAA..AAA.DDDCBCBbb.AABAC..FBBBAA...a.B
........................................AABbbcdB...AA....AABAbaabaB..EABBAAA..a.A
........................................AABbbcaA...AA..A.A..ACcbcb.DDCa.aAAA..a.A
........................................AACa.bcA...AA...AA...ABcdcccbbbabaa..ac.A
.........................................AAACDCA....AAAAA.....AA.AAAccbbbbbbbbB.A
.............................................AAA.....AAA......AAA..ABDbcccbccc..A
.....................................................................ABCcccccca.A
.......................................................................AADbddcCAA
.........................................................................AADcdCCA
...........................................................................AADAcA
.............................................................................AAAA
]] },
    side_g98 = { 0, 41, light = [[
AA........................................AAAAAAAA..AAAAAA.......AAAA
AAA........................AAAAAAAAAAAAAAAAAAAAAAAAAAADDAAAAAAAAAAEDAAAAA
AAAAAAAAAAAAAAAAAABBBAAAAAAADaDCECBBBBBCBBAeeeeeeghhhcfeDEGGIIIGIBGIFFGFA
DedddffcedfIIfebBEGHIIIIIIHDFFFFDDBB....d.ADDDADD..cbDEEEBafAFIIIIEIIGHAA
AbbBac.bAbDHHEDFDDDDDDDIIGGFDDFCCCC.........bbBBBBBBBBBBBCCCCCCCCCCCCCCAAA
AAbbdbAfddaFFCCCCCCCECCCCCCCaaCCD......C....cCAAA....BBABBBBBBBBBBBBBBBA.AAAAAAAAAAAAA
.AAAAAAAAAcDD..........CCCCCaeBA..........c.eeaaaaaaa..a.........aBAA..BB..AA.AAABBBCAAAAAAAAAA
.........AADDAAAAAAAAAAAAAAAeeAAAAAAAAAAAAAAAAAA.abbbbbbbbbbbbbbbbaaaaba.BB..BCCBCCCCCBB....aAAA
...........AAA..............AAA..............AAAAAAAAAAAAAAAAAAAAAAabbccb.ABBADBBCCCCCCD....A..A
................................................................AA..AeAAcba..a...ABBCCC....b.A.A
.................................................................A.A.AA.Accbbbbaa..ABCBcebecb..A
.................................................................AAAAAA..Aecccbbbaa.dccdggfd...A
..........................................................................AccAccbbaaa..dehge...A
...........................................................................AAAAAAbbaaaafgggd...A
.................................................................................AAbbaaaa..a.A.A
...................................................................................AAaBC....C..A
.....................................................................................AA.......AA
.......................................................................................AA.....AA
.........................................................................................AA...A
...........................................................................................AAcA
............................................................................................AAA
]] },
    side_irstg44 = { 31, 29, light = [[
...............................cc
.......................A....AAA..AAAA
.......................AAA..Accccccc.c
.......................AIGAAACCCBBBB.c
.......................BIIFECC.aaaaa.c
.......................AIGAAA......AA
.......................AAA..ccccccc
.......................A....A.....A
............................A..AA.A
........................AAAA.AA....AAAA
........................AAAAA..AA..AAAA
..............................A..A
ACA.....................AAAAA.A..A.ACB
ACA..................AAAACAbA..AA...dB
.AA...AAADBEGGFDCCCCBAEEBAAABGIGGE.A..AAAAAAAAAAAA
..A...AABIIIIEdffeecfAEEIGG.deda.EGaACcfeca.AAabdG
AAAAAAAAAHDHEegggfebb.CEGFGHGGFCAdefcd.ged.BCCAAbF
........AAAAAAAAAAAAAAAAA.CCA.......BCAADdb.CBBacF
.....................A.....aaddefegdA...AAECABabdC
..........................BA.adefffcA.....AAEDccdA
..........................A.a..AA...B........ABBeA
..........................ACdBA...Aa.A........AABA
..........................ABcBA....AABA
..........................AbdC......BcBA
..........................AcdC......A.A
.........................AAbcA......AA
.........................AAcaA
........................A.abA
.......................AABAAA
.......................A.CB.A
........................A..A
........................AAA
]] },
    side_johnson = { 0, 34, light = [[
..dddd
..ddddd
..dd.ddd
..dd..dd
..AB...dd.............................................aa
..AA...ddd........................................aaaaaa
..AaB...dd.................BBBBBBBCCCAAAACBAAAAAA.......AAAAAAAAA
AA...AAA..AAAAAAAAAAAAAAAAAGGFCDCCBAcabaacc....cc..a..dcdcba.A.aaBAABcAAAAAAAAAAAAAAAAA
Agebbb.gfedc.CFGHHHIIHGGHIGIIHFEDDCAA.bbacc....cc..dh.hg.........B.AcBgc.a.....aEEC..A.A
A...............AAAAAAAAAAAGGEEDBCBCAaabaaa...a.........AEDFFFDGED.Bb.dbcg.g..abABCCCD
AAAAAAAAAAAAAAAAAAAAAAAAAAABBBBBcc.aaaccaaa.cc.a.......AAHIIIIIHGECDB.dbcg.g.A..ABCCDD..AAAAAAA
...........................BBBBBccaaaaccaaa.cc.......deeEAAAAAABBdbA...Bgg.g.ca.AABDDDBBDaB...A
...........................ABBBBBB.AAACCAAAABBAAAA..................aea....g.edcbb.BCBDCCBA.aaA
....................................................a.dbab.a...............g.eedcbb.ABCDCDB...A
...................................................Aa.abc.AA.................B.bcccba.BCCBC...A
...................................................Aa.cddccbA............AAAAA.cdccbaaAABBC...A
...................................................A.AAAACB...AAA...acd.......AAAA.B.A.a.AB...A
...................................................AB.........AAAAA..cd.A.........AAA.aBbbC...A
...................................................AB............AAA.edc.A...........A.abca...A
...................................................BaA.............AA.dAaA............A..Ca...A
...................................................a.A...............Aca..A.............A.....A
..................................................AabA...............AcbaAA..............A.a..A
..................................................AB.A...............AbaaaA...............AAAAA
..................................................Ab.A...............AAAAAA
..................................................Ab.A
..................................................Aa.A
..................................................AAAA
..................................................AA.AA
.................................................AA..AA
.................................................AA..AA
.................................................AA..AA
.................................................AA..A.A
.................................................AA.AAAAA
...............................................AA.AA
...............................................A...A
...............................................AAAAA
]] },
    side_k98 = { 6, 40, light = [[
...........................................................b
...........................................................h
...........................................................b
......................................................EGEB
.................................aeeeeeeb...afdcBEGHHCIGGHEBbb
.ba.........A.......baFGGGGGGGGGFaaaaaaaaaaaaaa.....ABAA......b
.aaa....AAHGGIAAA...g.DDEEEEEDEEEDDDDDDDCCCBCCCBBBAAA.aaabbbcc.Ec....cGGb
..........EBBGFEEBB.h.BBCCCCDCCDDDDDDDDDCCCBBBBAA..aa.aaabbbcccccaEFEbddddd.AAFFFHGG
..........affaceeee.h.DDDDDDDDDDEEDDDDDDDDDCCCCCBBBBAAAA.cddeeeedddcccdabcccFddddeeeef
.........................................................aaaaaaBeeeddeeAa.cGfacddeeeea
...........................................................a....Edeeeefcac.chcAedeeeeA
.................................................................abfebffffeccFdeeeffeC
...................................................................c..aDbffebfffeffffD
.........................................................................aEafffffffffD
............................................................................aEbfffffgF
...............................................................................aDbgggF
...................................................................................DcE
]] },
    side_m1 = { 10, 41, light = [[
...aa
....ba......a.....................................AA.AA
.AAAAAAAAAAAaba.AAABCCDDD.Accba..ABCCCDDDDDDDDBAAAAAAAAAAA
AAAACCDDEEEEbcbb.aAABBBCC.a...............CCDECCHHIEbeDFGD
...DFFGGHHHHHHHHHGGEDDCC...bcbcbbaa.a.AABBBCCDDDEEGGGEEEDDC
..........................acdccccbbabaaa..AABACDDDDDDDDCCCCA
..........................addddcdcccbbbbaaa...BBCCCCCCCCBBBb
..........................a..dddddcccbbbbaaa...AAAAAAAAAAAABb.A.AAAAAAAAAAAAAAAB
...........................a.........................b.bbbAABCCBBCBBCBABAA..aaaA
.......................................................a....AABABBBABBBABBAA...A
....................................................a.......AA....aaaaAA.AA..aaA
.............................................................A.a.ba.bb.aaaabaabA
....................................................................babbcbbbcccA
...................................................................aa.bccccccddA
......................................................................aa.ccdddd
.........................................................................abbddd
...........................................................................a.bB
.............................................................................AaA
]] },
    side_m1919 = { 0, 40, light = [[

.................................................AA...............................Bb
...........................................................CCCC
..................................................BDDC..adbdcedCEEEEEEEEEEEEECCCCCCCC.ADBA
AA........C..CCCCCEEEEEEEEEEEECCCCCC.C............CCCCCCECba.BbdBbdbcdddbdbAecdabdabABDBBB...........BB
DC..acaCCeeCCEeAGGAeFIIedIIHfDHGddEEEfbCCbdB..CDBDabbbbbbGBCDAECEBC.caacabBaBEaCEGECCBC.e............CC
CCA.Bab.adcB..aDFG.CGIGDEIIHBGHFCbDDDccA.bbA.ACDCDabbbbbbEBba.cCaBbAIIIIIIHHHGGGFccCCCCCC............CC
.........CCCCEEEGGHHHIIIIIIIHHHGGGEECCCC.........aceebbbbCdbddceadebGEEEEEEEEECCAaBBBBADD............BB
.......................................................CCCceddeefgefgfghgfhggffefecccAADD
..................................................CBDBabbdcedeebCCCCCCCCCCCCCCCCC......CCBA..........bb
..................................................A.....bdeefefa......................Beggb..........cc
...................................................cbAA....CCCC........................CCC...........dd
...................................................c.....CC
.........................................................BC
........................................................Ced
........................................................CfgC
........................................................CgA
........................................................CcC
........................................................aBA
]] },
    side_m1941 = { 4, 42, light = [[
aefeA....................BCaadddefgggggfffgddb.AAcBDDEFFFFGDDACcBA
.bABaCDDDGGGHHHHIHHHHGGGDDCBAbdeefgehffgffeddBCCEDEGGIIIIIIIGGEFFA
abBBDDFFFHIIIIIIIIIIIIIHFFGF.dceegggfgfhfffffABBEEGGHHIIIIIHHFFDDba
.AAAAb.cAAAAAAAAAAAAAAAAABcdccbcc.AAABABCCDCEBCCCA.CBECCCCCDDCCCCCdb
.....bdb..................ffeedccbcbaABBCDDDDAAAABBBadfeefeeeedddc.CD
..........................cffeeddcbb.ABCBDFDDbbbbbbbDffffffeeeedddcbBCCCDDDDEEEEEEEFFFFFC
..........................adbbddddddbaa.ABEDCeeeeededfffffeeebeeeedddbaa..ABBCCCDDDDDDDE
.............................ABBA.A.aaaaa.BCafffffecfggggfffeBefefeedcca..ABBCCCDDDDEEEFb
....................................BCBDEDCBbgffgggffgggffeeeceeeeeeedccbbaBBCCCDDDEEEEEb
..........................................BCcheeehhhggfd.AAACFBB.BBdeedcccb..AADDDDEEEEDb
............................................hggggffhec.......A..A..AAdeedccba.ABCCCDDDDDb
............................................ahhhhhhhA........CBBC.....ddcbccb..AABBCCDDdb
.............................................................BAAA.....AABAB.abaa.BBCCCDcb
...........................................................................ABB.a.AAABCCbA
.............................................................................ABBa.AAABCbA
...............................................................................ADA...ABb
.................................................................................BDB..Cb
...................................................................................ADBCb
.....................................................................................AD
]] },
    side_m1A1Carbine = { 22, 43, light = [[
.................................aa
aaaa..............aCaaaaaaaaaaaaaCg.........aDD
aCaC..............CB...AABBBBCCCDCeDE......Hcccc
ddDaddgfGGIIIIIGGEGDDCCCCaaaaaaCCBDDDGGGIIIIIIIHG
aC.CDDGGEEGGGGGEEGabbb..aaaaaaaaa..AAABBBBBBBBBABBBB
..........cccBDa.hBcccccbbbbbccccbaaaaBBaaa.....aaaBAAA
.................aaaaadaabbbccccccccccBAbccbbbbbcccbaAAAaaBBBC
....................................CDdDhf..aaaaaaabbbaA..BCCCCCCCCCa
....................................AAdd...a.a......acb.A..BCCCDDDDDCDDDDa
....................................aBdc............aacbabbaAACCCDDDDDDDDa
....................................ABff..............acccccbaABBCCCDDCaC
....................................D.eA..............acbacccb...AACCD.CB
....................................DDBC....................abaaa..BBCfBb
...................................DDaBA......................aaaaaAABdAa
...................................DADB........................a.aaaAaaA
..................................DDDDA...........................adaaAa
..................................DDDDD..............................cB
]] },
    side_m1Carbine = { 24, 44, light = [[
...........................................E
.C................CCCCCCCBCCCCACaCE......HHIHG
EGGGHIIIIIIIHGGGEECCCC........CCCEEGHIIIIIIIIIH
GGHIIIIIIIIIIIHGGEabbbb........CAAA.AABBBBCCCBBAE
.........HIIHF..CCaccccccccccccacbaccccaaaa...aa.Aa
.................C..............bddbBbababcccccccaA.b..BBa
...................................eBe..........abcAAA.ABBCCCAa
...................................eAe............eca..a.CCCDDCCCCB
...................................eAe.............eccbcb..CCCDDDDD.D
...................................eAd..............cdcccbbaABCCCC
...................................bA...................abbb..AABB
..........................................................aaba...A
.............................................................aaa.c

..................................................................A
]] },
    side_m1CarbinePara = { 22, 43, light = [[

...................CC............Cg..........EE
CC.E..............CCCBBBBBBBBBBBACgEE......Ibbbb
BBGD.deeeeeeeeeeegHGEEDCCC......C.EEEEFHHIIIIIIIH
CCEEGGHHIIIIIIIHHH....BBB........BBBDDDDDDDDCCCCBBBB.AAc
..........bbbCE..hCabbaaaaabbbbbbaaa.aCC.aaaaaa....BAABAccccc
......................bbbbbbbbbbbbbbbADDBAAA.......AbAB.....ccAAAAAAeeeeeeee
....................................DDeDhf.........AcAaBA.....cccccc.......e
....................................BBec............ACbAB.....cBBAA........e
.....................................Cee............Aa.b......cBBAA........e
....................................BCff............cA.acA...eccccce.......e
....................................DAeB.............A.ac....e.....e.......e
....................................DDCC.............c......ee.....ee......e
.....................................................Ac.....e.......ee.....e
.....................................................eA....ee........e....ee
......................................................eeeeee.........ee...e
......................................................................ee..e
......................................................................eeeee
]] },
    side_m1Shorty = { 20, 40, light = [[
...aba
...bCb.....a
.bbAeAACCCCCAAAbbbbbbbbbbbbbbbbbbbbb....AAC.A
abACdEEGHHHHDBBEDCA.....BCCDCBBBA.a.CAAAAAAAAAAA
..aCEGHIIIIIDBAGDCCAAbbbbbbbbbbbbAAACCEDabdeBDHIA
............GGEE.Abaaa.....AAABABBBCAACEEGHHHHHGEa
...............Aaab.aa..baaaaa.a.AAABBBCCCCCCCBBCBb.abbbbbbaaaaa
...............bcbcbcbbbbbbbbbbbaaa.BBBABBBBBB..Aab.abbbbbbaaaaa
...............bbbbddbbbbbbbbbbbbaba.a.a..AAAAa...BbaA.aaaa.BBBB.....C
.....................aaabbbbbbbbadddddaaaaabbbbba.a..............a.BBA
................................aaaaaaa...bbabbb.a...............aaBBA
..........................................abbbba..a........a.....aaBCA
...........................................a..a....aBAbaB........aaBBA
....................................................ba.abb.a....aaaAAA
....................................................ba.abb.C....aa.A.A
..........................................................abbA.aaaA..A
.............................................................abbAB..aA
................................................................abbAaA
...................................................................abA
]] },
    side_m2A1Carbine = { 22, 43, light = [[

...................CCC...........Cg..........EE
CC.E..............CCCBBBBBBBBBBBACgEE......Ibbbb
ddFaddgeeeeeeeeeegHGGEEDCCC.....C.EEEEFHHIIIIIIIH
.C.EEGGHHIIIIIIIHHB...BBB........BBBDDDDDDDDCCCCBBBB.AAc
..........bbbCE..hCabbaaaaabbbbbbaaa.aCC.aaaaaa....BAABAccccc
......................bbbbbbbbbbbbbbbADDBAAA.......AbAB.....ccAAAAAAeeeeeeee
....................................DDeDhf.........AcAaBA.....cccccc.......e
....................................BBec............ACbAB.....cBBAA........e
.....................................Cee............Aa.b......cBBAA........e
....................................BCff............cA.acA...eccccce.......e
....................................DAeB.............A.ac....e.....e.......e
....................................DDBD.............c......ee.....ee......e
...................................DD.CA.............Ac.....e.......ee.....e
...................................DADC..............eA....ee........e....ee
...................................DDDA...............eeeeee.........ee...e
...................................DDDD...............................ee..e
......................................................................eeeee
]] },
    side_m2Carbine = { 26, 44, light = [[
cca..............bbbbbbbbbbbbbcca.......bCca
cCa.............bEDEEDDCDDCBBCd.Cb.....FHIGF
CEHIIIIIIIIIHFCC....ccccccc....CCFHIIIIIIIIIGbb
CCFFHIIIIIHFFCC..eggffccccccc....AAABBCCABBBBDc.cb
.........CC.c..cdaeeeedeeeddddceeeecddbbbaa..AABCdcbcccba
...............acccccccccccccccccccCddbaA....aaA.BDcCCCDEdccbba
...............................Bad.bccbbccbbbccAaBCABBBCBBBCDDEccbb
...............................Bae.A.accca.....bc.ABA..A.BAA.aaaCBc
...............................cA.aA............bfbbbbbba.AA.aaD.Bc
...............................BeA.A.............cf..bccbbbbbcaDcAb
...............................dBd.A.............aaabcd.ccccccccDda
...............................AAAAA..................accAcdcdbcAc
.........................................................bcBadacBb
...........................................................bcdacea
.............................................................accc
]] },
    side_m2CarbineA1 = { 22, 43, light = [[

...................C.............Cg..........EE
.C.C..............DDCCCCCCCCCCCCBCeEE......Hbbbb
ddDaddggeeeeeeeeegGEECCCC......CCCEEEGHGIIIIIIIHG
.C.CEEGGHHIIIIIHHGAAAACCBABAAAAABCCCCCCDDDDDDDDCCCCB
..........bbbCE..hC.aa....aaaaaaa..AAADDAA.AAAAAAAABBCA
.....................abbbabbabbaabbbbbCB.aaabbbbaaaa.BCB.aC......BBB
....................................DDeDhf.........abaACBBCbA...DB
....................................BAed.............bbABBB..C.BE.A...DDD
.....................................Bed.............aba.b.caaabDBBCBBEEE
....................................BCff..............abbbaddcccCbba..C.C
....................................D.eA...............bbaadddddBcaaaa.CB
....................................DDBC...................dddddAccccaeCb
...................................DDaCA...................dedddAddddccB
...................................DADB....................ddeee.ddddd.B
...................................DDDA..........................dddddA
...................................DDDD..............................cA
]] },
    side_m3 = { 39, 43, light = [[
..............AAA.............AA
...........AAA...AAAAAAAAAAAAA..A
AAAAAAAAAAABCDADEEC.CdbAAAAEcaBCA
AHGEEbefc.AFfEAFEFEFBaIBBAAAEEABA
AAAAAAAAAAADeE.ABEAAAAAAAFGAAA...AAAAAAAAAAAAAAAAA
..........AAA.CD.........DC.BcDAAAAAAAAAAAAA...A.A
.............Afe.ABbddcccCAAAdcB............AAA.AA
.............AfhA..AAAA.BAA.BdcA.............A..AA
.............AbcA......AA...AddDA...............AA
.............A..A.......AAAA.bd.A...............AA
..............ADA...........A.ddB...............AA
..............AFA...........ADdcCA..............AA
..............BGB............BBAA
..............A.A
..............AgA
..............AhA
..............AhA
..............AgA
..............AeA
..............AbA
..............AAA
]] },
    side_m38 = { 13, 39, light = [[
....bc.................................bddddb
AAAAffAAA....AAAAAAAAAAAAAAA....aaaaaaafccBBDaaaaaaaaaaaa
CCCCCCCCBBAABBCCCDDDCCBA.abccdbefgfeeeebdaaCCCCCGGGCCCCbAEEA
CCCCCCAAAAAABCDEGGGHGGGGDDDCabbeffdggefbeeeeeeeeeedddEdDBDDB
CCCDDDCCCBBBCEFGHIIDADBBBBBBBAAA.adgfdeBBCCCCCCCCCBBBBCedBBB
ACDDDDCCCFGHCCCCCFGDdaDBBBCCBBCCCCBBBBACCBBAAABBCBBBBBBCAba
.........aba.......bddAAAA....ABBBBBBBBBA.aaa.A.A.AAABBCCBAAA....a......aaaaaaaA
...................acdbbaaaabbbaaabb...abbbba..aaaaaa.aBBCBA.a..ABBBBBCCCCCDDDDDDDDb
.......................b.bbbbbbbbbccbbbbbbbcbbbbbbbbbbbaaBAABAAA..BBBBCCCDDDDDDDDDDb
.................................ABCaBbbabacbccbbbbbbbbbbbbaAAA....ABBCCCCDDDDDDDDDa
..................................DCCA..........cbabbacddcbcb..bcacaaABBBCCCCCCDDDDA
.................................A..AA............A.AACCAebcccccdcccbaaAABBCCCCCCCCD
..................................dbc.............A.A.A..AadddddeccccbbbaAAABBBCCBBC
.................................accaa.............AAAAA...adddeedddccbbba.....BAABC
.................................cbbA.......................fddddccddcccbbbb......AB
.................................dCEE........................ffc.cAC.bdccbbbbbb....B
.................................eGIE.................................b.ccdbbbbbbaaA
.................................gbFa...................................AbAbdbbbbbbA
.................................heee......................................AcAbbbbbA
.................................egff.........................................Ac.ccC
.................................hddg............................................AcA
.................................gfff
.................................hfgg
.................................hffg
................................bggfh
.................................ghhd
]] },
    side_mas36 = { 10, 41, light = [[
..........dd.............................................g
..........BB.............AAAAAAGEFD.ACCDDDED.........geeee
ccb.BCCDBCebDDEFEDCBAAacdfBheeecbaA.ACCDEEEEGeaFFFFCCGehgf.ee
CCDGGHHIHFfcDDDDCCCCCCCCCDghDCCCCCCCCCCCCCCCHEFIIIIFFHbhgdbcc
...HHIIIIICGeedcaA.BCDDDCBfgfededcb.ABCDDCCACAAAAAAAAEEAbabaA
..........GHfeddcb.ABCCCB.Afffeedccb..BBCBB.ACCCCCCCcCcdda.A.AAAB
...............................Aedcbb.AAAA..b....cccc.dde.cbABBCDAAACCCC
............................................DeeC......edddccaABCCDEDDDDCCCCCCCC
..................................................e...e.cddccbaACDDEDDDCCBAa.abCCCe
..................................................e...e.e...ccba.BCCCCDCBBBA.abcddc
..................................................eeeecee.....cc.AAABBBBBAAa.abcddc
................................................................cc.a..A..a.abc.cAdc
..................................................................ccabaababcbccaddc
....................................................................cbbbbcccddddeec
......................................................................cbccdddebeaec
........................................................................cbdddeefefc
..........................................................................cbeeefffc
............................................................................cbeffgc
..............................................................................caffc
................................................................................cbe
]] },
    side_matchGarand = { 10, 41, light = [[

....b.......a.....................................A
....c.......ABABBBAAA.BAA.ab.........AAAAAAAAABAAAAAAAAAAA
...BCDDFFFFFA.AAA..A..A.a.a...bbb........CCDEEDDIIIEeecEFDA
...DFFGGHHHHHHHHHGEEDDCC..cAAAA..AAAA...AAAAABDEEGGGEEEDDC
..........................a..AAA.aaaaaaaaa....AAAAA.......aA.........aaaaa
..........................bbcbbbbbbbbbbbbbaaaaAAA..aaaaa..ab..a..........a
..........................a..dcbbbbbbbbbbbaaaaaaaaaaaaaaab.ab.bbaaaaabbbbbbbaaaB
................................aa........bcccccb..bbb.bbbbaaa..aaa..aaa.aaa.AA
..........................................aaaaaaa......a....aa.aaaa..aaaa.aa.AA
....................................................a.......Aaa.a.aaaaaaaaa..AA
.............................................................Aab.bb..aaa.aa
...............................................................a...bcb.aaaa
...............................................................a....bb..aaaa
.......................................................................bba.a
.......................................................................a..bb
...........................................................................a.ba
.............................................................................AaA
]] },
    side_mg15 = { 14, 37, light = [[
...............................................................................EF
...............................................................................EG
...............................................................................EG
.....Ac.....................aa...........ABDD..................................DF
.....AC.....................Aa..........BCEACA.Aaa..a..............aaa.........CC
.aAAD.BEGGHHIIIIIIIHHGGDDBCBaDCaaaAB....FFHIIHAAGIGc.EBCBBaaaa.ABDDA.a.........AC
.B..BAAFGHIIIIIIIIIEDfFGDDBBa...a..BDDGfIIBIIIGHHGFABGGDDBBBBaCbBBDE.aaaaaaaaaacA
aa..bBBDAAGAAHAAIAAHAADAABEa.aa.aaBfecfeEFGIHEEFEA.DDDDBBBaaaaad.BBDD.abBCDCAAbdB
aa..eBBBBBBBBDDDDBBBBBBaaBea.aa.ad.fecfgDCEECBefcDBA........aaaf.b.BAAAbBCDCAAbeA
.a..dBACBCABCDAeedcbcb.b.DhB.aa.aecfefgha.C.cbdgfeeaAaaaaaaaaa.fdaaAB.bbACCC.Abd
..AA......acfBBBBBBffaaaaBhBAaaAaaaaaaaaDDCAbbefdfedcaaaaaaaaaffecaaaaaaaaaaaaada
.........abdBdhgebaaaaaaaaA.............CAABbb....BbbcA.....baaaa..............cC
..........aaaaBBBaa.......c.............CDCBbA...aaa....CCCa...................bF
..........................aa............Ac.CDD....a...aAbcaa...................bF
........................................AcADAc....aaaaaafedCa...................E
..........................................CA............abecca.................aE
.........................................................bcbda
..........................................................abba
...........................................................bea
]] },
    side_mg34 = { 19, 46, light = [[
.........................................................AA....................................................................AABA
........................................................AAAA......AAAAAAAAAAAAAA............................................AABEAaA
..........AAAAAAAAAAA...............AA.............AAAAA.Dd.A.....ABddddcbbbccdaAAAA.....................................AAAEC..aaA
..........Cfec.aaCaAA...............D..............AAad.A.f.DAAAAA.AABBBA.......BBDDBBAAA..............................AACDAAAA.bBA
AAAA.AAAAA...........AAAAAAAAAAAAAAAAeAAAAAAAAAAAAA......bgAhghhgfdC.B..........Caaaaa.daAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEBaAAAAAAAA
Dab.B.aaaaaaaaaaaaaaaaaCAaaACAaaACaa.baaaBBaACAaaaaaaaC.Aah..AAAAAAADC..........DCCCCa.ggfedccedc.BC..AA.fffeeeAdccbbaaABBBBBBBAB
Adfgh.aaaaaaaaaaaaaaaaA.ABaD.ABaA.Aa.baaaA.AA.AaaaaCCCC.bAhAAcBBBEEEGIAAAAAAAAAAFGGGDDAh...............A.eeefde.caa.AABBBBBCCBBEA
.deed.aCCCCCCCCCCCCCCCD..BCD..BaA.Aa.AaaA...A.AaaaaCCCC.eAfAABEGGGIIIIBIIIIIIIIIIIHHGGAhA.............AA.dddefg.ddcbaaBAACABAAAEA
CAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA.D....AAAAAAAAAAAAA.CAgAAcBBBEEEEHAIIIIIIHHHGGGGDD.ABgffeedecaBCBA...effdeeAeddccaa..BABBBBDA
...............AICAGIA..............A....A.............AAaf...AAAAAAAADDDDDDDCCCCCCCCA...ggffedfbBAA.DB..AAAAAAAAAACbbbaaA.BBAADA
...............AAAAAAA................CeaAA............AADb.ffeffgfg.AAAAAAAAAA................AAA.A.AAAA..........AB.bbaA.AAA.CA
...............CaDDD.AAAAAAAAAAAAAAADDfccfA............AAAAAAAAAAAAAA..........AdDACcA.AABDDBAA...CgA...............AADba..A..ACA
..............ADDdA.dedddcecffeeddfefgfcfeA....................................AA.AcDCABDDCCB.....AAA.................ABAa..A..B
...............DAA..egfffedeedddaBa..AAdACA...................................AA..AaDCAACCCBA..........................AACAA...C
...............AAAAAAAAAAAAAAAAAAAAAAAAAA.....................................AA..Ab.AAACBBAA............................ABBaabC
...............................................................................AA.AAA.AABA..AA............................AACabC
................................................................................AAAAAA..AAabBA..............................AB.C
.................................................................................AA.....ADbAcAA..............................AAB
.........................................................................................AaaaBA
.........................................................................................ADbbbCA
..........................................................................................A.ccBA
..........................................................................................Bac.CA
.........................................................................................ADcBAA
..........................................................................................BBA
]] },
    side_mg42 = { 15, 40, light = [[
..........................abb
..........................a.b...........aaaaaaaabaaa..............bba..............abbba
bbBBBDEDFFHHHIIIIIIIHHFFFDDDBBBBbbba...BbbCCCFFEHHHIIIIIHHFFaaa..abab...........abbaEEbb
AADDDEFFHHIHIIIIIIGCAIIHHFFDDDBBBBbbbBaDdBBBEFFFIIIIIIIIIGGFEFCEBBBaBbbbbbbbbbb..CCDDcb
CAb.BCADFEFGGH...IECAH...EdececdabBCBCaBdddBBBEEHIIIIIIIIHHFFFDDDBBBdddddgBAAAaaBCDCDA
aAddBbcBBaacADDDDdeefcBBBBfededdabAC.Cf.BBBBBDDDDdeD.fffffCCfffffeBeffffffBcddc.ABBCDA
bbbbbbbbbbbBBbbbbBBBBBbbbcfefecdabBC.AfggggggggggffgffffffggfffffggffffffgBeeedda.ACC
.........abbBBBBbbbbbbbbbbBbbbbbbbbbbbBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBbbbbb.bbaACb
........abeAehgfcbbbbbbbb.......................abccc.aaaaabbbbba.............a.bba.Ab
.........abbbBBBbb.......c......................aba..aaA.Ab...................bbab.AAb
.........................ba.....................ab...a.ccbb...................abbbaeAb
.................................................bbbbbbfeeBb......................abbb
.......................................................bcedca
........................................................bdceb
........................................................abbbb
........................................................aaceb
]] },
    side_mp40 = { 33, 39, light = [[
AB
ABA
ACADEGFAAAABEEDAAAAAAAAAA
AACGIIIIIIIHFDaeeeeedcccc.AAAAAAAAAA
...AAAAAAAAAA..CCCBB..egg.aa....fdedA
............C.Ba...a.......CB.BAdddb.A
..............AacccB.fgffbGHGAADHHGBCC
...............A..a.CdBBbADDFDDDDDDGEDA.............AA
...............Ade.A...CDEEGDFDDDeeFA.CA............AA
...............A.cA.ABBB...b..bffffd.b.AAAAAA.......AA
..................A.....AAAAAA...C.AbaAAAAAAAAAAAA..A
................A.A...........AA.A..AAA.....AAAAAAA.A
................AGD...........AAAA.cBA...........AA.A
................AIF............AAAAAbA.............AA
................AGD................AbC.............AA
................ABC................A..A............AA
................A.BA................Aa.A...........AA
................A.BA................AabA...........AA
................AABA.................AAA
................AB.A
................AB.A
................AB.A
.................AbA
.................ACA
]] },
    side_mp41 = { 22, 42, light = [[
..ehd..............................accc
..ebeAAA....aaabcdEFCCda.bdddeeBBAAAd.B.bcddeecbaA
..BEEBFFHIIIIIIIHIIHFDEDC.cdbbcBBAADIIIHHIIHFFECabc
...AAAAAA.aabccdEGFEDaCBB.bcbBBBBCBCDDDDDDDCCCCCbee
................abbcddbbbccdBadbaaABAAACBBAAABCDCBd
.......................abbbcadfeddcbba.AabbaAa.ACDDBA..ABBAA.A
.......................aaa..befefeeddddddccbaabaABBCDBBDDCCCBB.A...a
......................aa.A...efffffeeeddcbbBbb.ABA.CDDCCCCCBCCCBCBBbbbbbaa
......................aAAB...............AB.fgc.ABCACCCBBBABBBCBBBABBA.abbb
.......................baa...............AA.dca...aDBBBAA..aA.BBABAA.A.abba
.......................bba.................Aa......AcBAA..abbaaa.a.ACCAabaa
.......................aE............................ccbbdebbbbbabbABB.cbca
........................EA...............................abAeAbbcbccbbcccda
.......................ACA...................................AaAbccccdcddd
........................AA......................................aabddddddc
........................a..........................................ccdedda
.......................aa............................................acdd
.......................bba..............................................a
.......................ccb
.......................ddc
.......................eec
.......................edd
.......................fdda
.......................ffd
.......................cdb
]] },
    side_pistol = { 50, 44, light = [[
AAAAAAAAAAAAeeeaAAAAAAA
AAAAAAAABAAAAAAAAAAAAABAA
AAAAFIHFCBdfffceaHIBAADA
AAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAABA
.....AAAAAA.ceCAbcdb.BbAA
...........AAEAAAAAAAAAA
............AA...A.AAA.A
............AAAAAAA.BAAA
..................AAAAAAA
..................AAACAAA
...................AAABCAA
...................AAACBBA
....................AAaaAAA
....................AAdbbAA
.....................AcAAAA
....................ACAAAAA
.....................AAA
]] },
    side_ppsh41 = { 100, 100, 24, 41, [[
......yxxy.............................!!
.....@x((x@.........................!y$**$!
.%x%x&(GG(zxxxxx%%%xxxxxxxxxxx%%%%xxx*(GG(&xxxxy
y&&%z(GGGWWG(I?/~~~/JI((GPIJLLM,,~LJIGGGGGG((((*@
.$z^*(((((Gi((>I??JIII(Gi>?LL~MNNMLJIGhSSSSSSSSS&$
..y%xxxxxxxxxxxxxxxxxxziWG>IJJLLLLJIGGSSSSSSSSSSRp$
......................!$*i(GGPr>>IISSlTlSSSSSSSSRRpx@!!!!)!!!
........................!@$(GIII((*SSSSSSRRgSSSSRRRRpz&&zpz&&xxxx$yy@!!!
..........................@(IJJJ@!@$&&&z&&&zSzz&zpRRRRhhhhgRRRSSSSSSSSz&x
..........................y(IJLJy....!!y!!!$^@y!!$zpQQQQQQQQRRSSSSSSSSRRpy
..........................$(IJLLy......$!..yy!$..@Q^pPPPPPQQQQRRSSSllhRRp$
..........................$(JLM~%......!$ymyymy...!!$jPPPPPPQQQRRRRSShhRp$
..........................x(JLM,%...................!xiiiiPPPPQQQRRRRQQQj$
..........................x>JLM,%....................y&xxziiPPPQQQQjjPjPjy
..........................x(JLM~%........................!$nPjjPPQQQjPPPi@
..........................$(IJLL%...........................@$xpjjPPPPPip)
..........................$(IIJJy..............................@$xpjPPOOi)
..........................$(GIIIy.................................@$&iii*!
..........................y*(((*@...................................!y$&x
...........................y$$$y
]] },
    side_pz39 = { 0, 31, light = [[
......................................................dfBBBCdAB
......................................................edECBEcaB
......................................................ecECBEaaB
.....................................................abcDDDDcbA
......................................................b.......A
.....bddbB...........................................eh........................................dgge
.....bceaA...........................................gh..........B.............................fdeda
.....dbaca...........................................hh.........B..............................fbeaa
.....ddbca...........................................df.........Aa...A.........................fcdA
.....bcbBA............................................A.........dA.cefgfeD.....................fe.b
.....bedA............................................BC........AGFBdggcCCEB....................fc
BbbA.cgfb..................AAABBBCCCBBCD.aa.AABCCDDCCDBCCBBAABCDFGI.hfEEFFE....................fbAB
.AAbAAhgdFHHIIIIIIIIHGECCCDDEFFFEEDCBbDDbba.Ba.ABCCDDBBA.AAA.ABCDEGbgfCBDECA...................fcBB
bA.dCbggdFEFHHIIIIIHGEDBABCDDDDEEEDCB.DBAAABCBCCCCDDDDDCBBBBBBBBCDDbfeAABDA....................fbCC
bABcAAeeb.ba.ABCDDDDCCCBAABBCDDDDBB.bbggaabba.ABBBCDCDDDBBBCDDDDDDD.edAABDA.a..................fbDD
adcA............BBBBA..............AAahgafcbba.ABABCCCDDBBBBCCDDDDDB.ADAbbbcAedaBCCBABBBBBBCCDAbaDD
.................aaaCAbdace.bbacdbBeggDDcdddccbbba.AABBBBABBBBCCCCCA.aAAAAabcaeaeCDAABCcBCAAACab.DD
.................aaaBaacceacabcaebaedddaAdddcdcbbba.a..ABABBBBCBBBB.aa..beacabbebCA.AACBfD.AADab.DD
.................aaaBaacceacabcaebbeefdB...ABA.ABCCCCBBBBBBBBBBBBBA.aafebea.bccAADAAAADAfD.AADabaDD
.................aaaB............A.dghAD.......................aabcBA.CebeadacAcaDBAABDAcDB.ACabbDD
................BBBB..................A...............................Cbbce.aAdc.DCAABBBBBBBBCAbbCD
........................................................................AdfBbacDD..............fcBB
........................................................................AghBfbe.f..............fbAB
........................................................................AhbCcaf................fb
........................................................................BCADA..................fdBb
.........................................................................ABCbAA................feb
...........................................................................Aa.A................fde
...........................................................................ABCB................fcfb
............................................................................DDD................acc
............................................................................DeD
............................................................................DDD
............................................................................CAB
............................................................................CABB
............................................................................BADC
............................................................................DDD
]] },
    side_scopedEnfield = { 9, 34, light = [[
..........................CBCB..............CBCC
...........................baBAababcccb.ACDECDCE
..........................cbc..bAbcabDEFFHIIIIII
..........................ddba.b.b.bBDGHIIIIIIII
..........................cbc..b.b.bbDEEFHIIIIIH
...........................baBAacabcdcb.ACDEDDCD...........A
..........................BBCC....AAccaAC...CCCC..........Ad
...AgA............................AA.dbAC..................A
...A.A..............AAAAAAAABFFGGEDD.bbcddeefeAA....C.dfhhA
...cgCDdCeddcbaaABCDEEEEFAEEEEEDDCBA.bbcddedfcfAbbddfegffggCC
Cdf.fFFDHEdcb.BBCDEEEDCBCAEFEDDDCDDCCCBBA..abbcBddddeeeeEEcgd
AAAcdHEFI.edcbb.BCDEDCDCeGEDEDCCBBAA.aabbccccbccddddeeeefffAA
.....FADIffedccaBBCDCCAAgGDDCCBBAA.aabbccdcdddeeeeeeffefFAfDfcA
.............AAAAAEFFDCAgGCCBCBBAA.aabbccdddeeeefffffgfggAffedeE
..............................................CB....E.dgg.fgfeedcba.ADDDDDEFGGGAAA
...............................................Abbab.bA.CAeggfeec.BCCDDEEDDCBA.bcd
................................................BbCb.bA..gb.Affedb.ABCEEEEDDCBBAc
..................................................AbABA..Ad.....cdbaBCDDDDCDCB.AcA
....................................................AbdA.AA......dcb.ACCDDCCCB.ac
........................................................AA.......AEb.BBCCCBAA..ac
.....................................................................ADBBBAAaabcc
........................................................................AA.aabbcd
..........................................................................Aacbddd
............................................................................Ecddd
..............................................................................ced
................................................................................e
]] },
    side_scopedGarand = { 10, 36, light = [[
...........................BBBBBBBBB
...........................BAAAAAAAAABBBBBBBBBCCCCCCCBBB
...........................BAAAAAAAAAAAAAAAABCCCCCCCCCBB
...........................BAAAAAAAAABBBBBACCCDDEEEDDCCB
...........................BBBBBBBBB......BAAC
....a.....................................BAAB........A
...aCa......aaaaaaaaaaaaa.aaaaaaaaaaaaaaaaaaaa....AAA.A
..BBdBBDDDDDAaABCDDCCDCCAaBBAA.AAACCCCCBBA..aaCAAA.....AAA
.DDDcFFGGHHHBbABBCBCCBBA.BaBaaaaaaaaaaaaaaaaaaBAbeefeffeeCA
...FGGHIIIIIIIIIIIHGGFFDDBcaaaaaaaa..A.AAABBBCaaaaBBBBBBaaa
.........................Bbabaa..abbbabaaaA.AABBCBBCCCBBBABAa..aaaaaa
.........................abcdccccbccbcbbbbaaa.BBAABBBBBBA.AAa..aaaaaa
.........................a.aaccbbbccccbbbbbbaaa.a..AAAAA.AAACaABA....BCCCCBBBBAD
..................................aaaaaaaabdddccAAAAAaaaaaAA..AAAA....AAAA..ACCA
....................................................aa..aa.AA.AAAA....AAAA...CCA
.....................................................aaaa....AAA.AA...AAAA...CCA
..............................................................CBaACAAAAAAA...CCA
..............................................................a...aaBAAAA....BBA
..............................................................a...aaBCAAA...AAAA
.....................................................................aaBB...BAAA
........................................................................aaBCAAAA
.............................................................................B.A
...............................................................................B
]] },
    side_scopedK98 = { 6, 38, light = [[
.......................................A.A.....AAA.....A.A
.......................................A..FFHIIIIIIIHFF..A
.......................................A....AFFAAAAAA....AAAA
.............................................AA..........c.hA
........................................................a.aa
........................................a...AA..AA...AAAbb....A
.AA......................AAAAAA...dcccdda....dedabbba.fggecgfd
Aaa....AAAAAAAAAAA..a.FGGGGGGGGGFa..................ab........aA
......AAAAHHHIBAAAAAe.DDEEEEDDEEEDDDDDDDCCCBBBBABBAAA..aaabbbcAEaAA.AaGG.AAAAA
A......AAAFEEHHGGEE.h.BBCCCCCCCDDEDDDDDDCCCBBBBAAA.aaabaaabbbcdcc.EFEcddddd.BAEFFGGGAAA
..........BeeBAcccc.h.DDDDDDDDDEDDDDDDDCDDDCCCCCBBBBBAAA.cddeeeeddddcddaacccFddddeeeffA
..........AAAAAAAAA.AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA.......BeedddeeB..cGe.cddeeeeaA
........................................................A......AEdeeeefc.c.agAAedeeeeaA
.........................................................AA.A...AAbfebffffebaFeeeeffeCA
..................................................................AbAAADaffebfffeefffE
.......................................................................AAAEafffffffffD
..........................................................................AAAEbfffffgF
.............................................................................AAADbgggF
................................................................................AABDcE
...................................................................................AAA
]] },
    side_scopedSpringfield = { 6, 35, light = [[
.................................AA.................AA
.................................AABBBBBBBBBBBBBBBCBAA
.................................A...AAAAAABBCAAAAAAAA
.................................A....AAAAAAAABBBBBBBB
.................................A...AAAAAAAAAAAAAAAAA
.................................AAAAAAAAA.AAAAAAAAAAA
..AA.............................AA......A...A......AA...aAA
.ADA.....................................AAAAA...........efC
.AfA.........................B...........................baAC...AA
AADAAAAAC..BBBAA..CBCDCDDDDC..DAAAABEEEEEDDDCBCBAaa......BCCgD.AAA
AdegfdA.fC.ADFFFEDDCB.acddef.aBCCCCCBBBBAA...BCBBBB......DCCfB.AAA
AAAAAAACdEEBCEEEDCBA.bcdeffg..ddddcccbbcccbbaaa..ACBBBCCCCC....BC
.......G.HIGHDDDDCBAAabcdeef..fffeeffeeeededdddccbb.AABBB.AAA.C
.......HIIIIIIIIIHHGG.........ffggfffffeeeeeeddddddccbbaaa.da.BCCa
..................................aaccdcccccbcbaddbacccbaaaC.C..BBCA.DDDDDDCBAAAAAAAAA
........................................................C......da.BDEEEEEEDBAAAAAAAAAA
........................................................AD........ABDDDDDEDAAAAAAAAAAA
.........................................................BB.......ABBCCCDCC.AAAAAAAAAA
..........................................................C........BBCCCCBBAAAAAA.AAAA
..........................................................ACDDD.....BcCCCAAAAAAA...AAA
......................................................................AC.AAAAAAA...AAA
.........................................................................ADBAAAA...AAA
............................................................................CBAA..AAAA
..............................................................................ADAAAAAA
.................................................................................BBAAA
....................................................................................CD
]] },
    side_shotgun = { 17, 42, light = [[
..............................................A.A
A........................................AAAAAdhd
.c.......................................Aghhh.fc
...AAAAAAAAAAAAAAAA..............AAAAAA
.ADGIHIIHGEC.cefhhb..............ded.CDAAAAAAGFFDBAA
.aBFFGEEDAcefghghh.fffffedbb.BBBD.bBDFFAA...IIIIGFADA
..AAAAAAAAAAAAAA....f.fAdBaCADDDE.......AAAAAHFFDD.ffD...AAAAAAAAAA......A
.................aa.f.f.e.a.A.C.Dchhfec.dddddddddcDgffa..CeddbaACDDEEDcbaA
................AA..g.f.e.c...C.C.AAAAA.AAAA........ahggfedcb.ACDDEEFE.ba
....................h.g.e.d...B.C...................AaAgffeddbaCCDEEFEab
....................h.g.f.d.a.B.c..............A..A....cgffeecb.BDDEFEab
..............................................A..A......ggeceecbABCDEE.c
.......................................................AdA...CdcaABDDDDb
........................................................AA.....CbaABCDDaA
.................................................................C.BCCDaA
...................................................................CBBCcA
.....................................................................CCCA
.......................................................................b
........................................................................A
]] },
    side_slamShotgun = { 17, 42, light = [[
..............................................AAA
AA.......................................AAAAAbhb
AaA......................................Aghhh.eb
...AAAAAAAAAAAAAAAA...............AAAAA..........A
ABFIIIIIHGFDBgdfghC..............adbBDDABAAAAHGGEDAA
.BDFGGFFEBadfghfhh.aaaa.AAAABBBC.aeCEFFAABBBIIIIHGB.AA
A.AAAAAAAAAAAAAA...A.AABBBCaDbCac.......AAAAAHGGEE.db.A..AA..............A
.................aa.a.b...A.B.B.bbhhedb.cccccccccbAdcd...Bba.ABCCCAbbaaa.A
................AA..d.c.b.a.A.cab.AAAAA.AAAA.........eddca.ABBCDDDDAcbaa
....................d.d.c.a..acab................AA..Bcdbbbba.BCDDDBcbaa
....................e.d.c.b.a.caa..............AA.A...Abdddccb.ABCCBbbaa
..................A..............A............AAAA.....Aeecbccba.AB.abaa
.......................................................Abc.A.bbb.ABaabbaA
........................................................AA...A.baa.A.cbaA
...............................................................A.b.AbacaA
.................................................................A.bbb.aA
...................................................................A.bbbA
.....................................................................A.aA
.......................................................................AA
]] },
    side_springfield = { png = "iVBORw0KGgoAAAANSUhEUgAAAGQAAABkCAYAAABw4pVUAAAIGUlEQVR42u3YTWxcVxUH8P+5932Mx+Px2E5SnLpNYiVuqeMmaRxKaKu0fGxQWERFRLQIJMSKRRdlQ6UiIVgUlRWiqEJUbBACiU2FKwSKFJEKKqWNS20R4nwShaRN0sQf8cy8ee/dew6L+bBdkbaUhjjt+Umj57m6T35zz3vn3PMApZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJK3bLofcwxD3/u4QOL1xajydcmH/qo/PCx7WOPhWH4qPd+LqDgicnJyfpquK7gvSYMDw8PJfXks845v3nz5vjUqVPprR6MkZ0ja0aGR34xsmWkWKvVcPDlg68A+OUtERAKgvvyPAeRsUR0P4CXV/uCb9u2reK938zMZSLqFiMFeAQwMGAwOdq9sLBQnJqeBgCENvzB1h1bI+PNr6anp2urMmVt3Xbv78qlnjviQrQtiqJCnuWYm5+rBzY8bawxBDICMcw+aiSNUhAE7F1aZfZVEakboCaEehzgj9bSFUBygs0EQsyILRCxQWwEsbUm9qBeh8ImIpjAyCUvEkMQsVBBRLoECMFcFCCGiBVQAJFAIKb5Q8gaQ0Gp3BPXa8k6kOmPoxhxHKFUKmFgoB8D/f3o7+9DpdKDa4tVXLjwFi5ffhtXZ2exuFhFI0lcnrvni4XCd29WCrtuQPZ/df+FL+394vo8dxBhGGPgnMO5cxcgsnTm7NVZHDp0CFEcYfTOCLdVIlhrYC3BkAFo5T8hIlhLsIZacwjGEC7Opjh8IoX4DPduihFHFlFgEFgCEWCoeSQQiJoXQEBrrHk9zIwsczhxvo4LCzGKxSKstUjTBsIoQiGOUCwW0d1dBDOjv78f9STFW29dxNWrs6jVqkiSBBZ48OjRo39dVSnr2MxMeO7c+WUj0jnIslFm7qx4AA/4HCIEZgIZQmBNJ0DWGFiL5scAgSUYSwgsod4wEAG6YoNP39MHFgF7AQvDe4GIwHN7bOnoWcCtD0QQGUa5aHBpvo60lkLIwtgQcdSNvkoFfX0VFAox5uYXMDs7h2q1hoX5eaSNGrx3AETy3B1fdTUkqdZ3XGssBCY10rqzpf0BAGOMEJFYa4dsYF+FCJLUY9EKwsAgCgyi0HSeDoIBgUFkmnc1ASwMEgMWwLQmGiKICIRbC8/NYDCvHFsKBjoB8cxgFgxWAtxWtvDtuT6D85eRJZdQqzLmnMA5Qe4F3gM9Ioi7DGYlQNGm/5ICfWPnzuEXJifPLHzYC75nz57g0KFD7n/Z9r7ntnhs59hoBNwXG3eXMdRniHqJUCGi3sCiEhjqDQLTG1jTHQWGorAZrDi06CkG6O0JkWSCg9MNlLsE+x8eAPuVd397sZkF3nNrTMDSCojnlfNbT5HvnL8soO1zWkdhgEVwvlbCwNr1uHLxn3CN6mzq8PThyWM/B8DvtgAPjo31JVE2ZFhuN6BBIQwaotsAWkeQNQKsEUg/WPrirmLJGPubP/9l8vEbFZD/6u6o1y/1MrtKiKCXhSsQu9FauYvI3Jk5WhdYlLsL1GUMhYYoIEJIhJCAkIAAne8UEIHadQUQELV/FC37u127ZOX3doqwgCUCi+DtRhFxzzo05t9EOUhQbTCuNfgks0w40GkiZCTSR4QNBGwEsIEEd4KkjNaT3L6Odm1bWEwAANYaGDJY84n1KJR66hMTB7pvekBuRIDT9HTIXAhFghAwoQiFImlkfRSL5BEHYWRYCmSkAC+9icevCwG+QyAhg24CRiNLe7sLpq87JuQeCA06dcqzIPMCEC2lWyylWOmk0ObT5jwjdx5Z7pHlDo3MNzculmDJYO3gELpKpXTipQOFD9SHrGatXOwAJO/3nLtH7/6ay9gdO3r8eQDY9Zld2xss6+uLiz+ZrdITpQJ9vhQbQJbSH0EQWgOR1oJ7hnMeuWumyZWptV3feKn2GdNMekYgzZ3hdXsd87F7V8Tu+wB9b3R09I7mplES8bT/yN+OTxx+feYLV2r8wzcXvNTSpcX2XlBv5KgmGeqNHI00R5p7OM9wywKxNL9Z4xwvr2FoBQkA6Lo9jv24BeTKldmLa9aubQyuX/vCps0bz85dXpiamppa2P3I7g23Dw4+WU+yb2dMXxHmqmMZt4SlO5+b23B+x1PBgnd8Xxrv9Gytglcq9yGOo4vHT5x+7iOXsj6omX/M/AyMs5X+3qf7Bnp/+8BDuy15XL5WrU+wk13Hj8+cBfCH8R13Hc4c/zQy3A1Z1gu9c/Fb9cO357QCISKtY7vWdLYU9Ru57b3ls9iePXvs9XqD8fEtw5zTj8F+H4knCIN5eTFv9UJY2TO1AyUiMIZgjIEhwtCGTSiXe175/cSfHtAa8p/JuzVqR46cPPP61IlHKbL3wIY/8hQd9WSRMzo1wnPzbUKnlix7akSWmlfPraIOqX/gt72qaXLyxAyApwA8df/2T25xod+X5/7Lzrlxzzkx++biL0tVLO3eRwAWEFGrqEMD8mE6/MaxkwCeBfDs+PiW4UIW7U9z91iaZlt9ljdTVqtHadcFabYyEAAM1oDcKEeOnDwD4BkAz+zatmV76vnraZo/Xk/Sdc035dJpJolab2bl+k+I1pAP0WtTJ9+Y/vvpJ0vltUODA737+is9LxW7Co4InXTWTGBaQ/7P9WYyB/AigBc/NbZ5KJPiN+uN9FtJkt4hEPjc1XTbe9PfuyGozo/szZx/pBhGz7XqkFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUWo3+DRQX6d1dbSgtAAAAAElFTkSuQmCC" },
    side_sten = { 28, 41, light = [[

.......CCCCCCCa..........................B
cCebbbbbbbbbbEeECCCCCdCeABCCCCCCEEEEECbCba
.CbbbCCEEGGGGIbHGAeheCCeB.CEEGGHIIIIIHEGEE
.CbbCCEGIIIIIIGIHGGEEACddaDCCGIIIIIIIGGHG
..CEEEGHHIIIIH.GGEECCC..CCCEEGHHIIIIIHHGE
..........................ad.BdEeECeeeEaCB
...........................AbcdCfbeeegCd.C.a
.............................bdBC.CCCC..CeeCaa
..............................abbbb......age..a
..........................................bg...a
...........................................b
]] },
    side_stenMKVI = { 16, 41, light = [[
bbbbbbbbbbbbb
bbddddddddddd.............a..........................B
bbfffffffffffEAAAAAAAAAAACgC..CCCdCeABCCCCCCEEEEEDbCba
bbbCCCEEEGGGGIA..........EeCCdgheCCeB.CEEGGHIIIIIHEGEE
bbCCCEGGGIIIIIBaaaaaabbbbEbCACCCCACddaDCCGIIIIIIIGGHG
bbbbCCCEEEGGGIIHHHHGGGEEE...C.......CCCEEGHHIIIIIHHGE
bbbbbbbbbbbbb..........................d.CdEdECeeeEaCB
.......................................AbbdCfbdeegCd.C.a
.........................................bcBC.CCCC..CeeCaa
..........................................abbbb......agd..a
......................................................bg...a
.......................................................b
]] },
    side_stg44 = { 31, 41, light = [[
ACA.....................AAAAAA.....ACB
ACA...................AAAadd.AAAAAA.eB
.BA...AAADBDFGFCCBCCBACB....ACCCBAcA...AAAAAAAAAAA
.AA...ABBIIIEddffefff.CCEBAafgdaaDEeACcfdcb.AAabdG
AAAAAAAAAGDGBegggfebb.CEFGHIIIIHHCBdcd.geb.BCDCAbG
........AAAAAAAAAAAAAAAAAAEGCAAAAAA.DCAADcbACDBacF
.....................A....ACAbbedfgdA...AAECBB..cC
..........................A..adefffcA.....AAEDbcdA
..........................A.a..AA...B........ABCeA
..........................ABeBA...Aa.A.........ABA
..........................ABdBA....A.BA
..........................AbdC......BdBA
..........................AcdC......A.A
.........................A.bcA......AA
.........................A.daA
........................A.ab
.......................AAB..A
.......................A.BA.A
........................A.aA
.........................AA
]] },
    side_svt40 = { 2, 40, light = [[
......AAAA........................................AAA
......AddA.................AAAAAAAAAAAAAAAAAAAAAAAAfA
......AADA...AAABAAAAAAAAAAAcacaacccccccccccccddddddAAAAAAAAAAAAABAAAAAAA
.AAAAAAAFAABBBBIIIIHHHFFDDbAaaAABAABAACABBCCDDddddddddddaaaCFFIIIIIIIFFDAA
.A....AdaaaCCCBIIBHBHAFAFDCAccAbbAa.AAAAABCCCCCCCDCBfeddcba.DGIIIIIIHGFFdA
.A....AdabccddAAAAAAAAAAAAA.AAAAAAAAAAAAAAAAAAAAAAAAdcffffbaACCDDDDCBB.bdA
.AAAAAAAAAAAAAAA..A.A.AababAdddddddddddcccbaAACCCCCBA...ABBCCCCDDDDDDCCAfAAA
.......aaaaaaaAAAAAAAAAAAAAAdddddddddddddccba.AABBBBABBBBCCCCDDDDDDDDDDCCBBAAA.AAAAAAAAAAAAAAAAA
...........................Adddddddddeeeeecdccbbbbba..AAAAAAABBBCCBCCCCCCCCBBAAACCCCCCCCCCCCCCAA
...........................AAAAAAAAAAAAAAAdddccccccbabaaaa...AA.AAABAAABABBBCBCCCDDDDDDDDDDDDDCA
.........................................Aeeeeeebbbbaaaabbaaa...Aa....aaa.aACCCCCCBBCCCCCBBBAADA
.........................................AAAAAAAAAAeeeeeA.aaaaaAAAa..aaabbbaACCCCCBBBCCCCBBBAADA
..................................................AAAAAA......AAAAA.bbbb.bcb.BCBBBABBBACCBBBAADA
.......................................................A......Aa...AAA....AbbA..a..AABAAA..BAADA
.......................................................A......A......A...A.Abbaabaa.a..aa..aaaCA
.......................................................A......A......AAAAA.AbbbbbbabbabaaabaaaCA
.......................................................A......A.............Ab.caabbbbbbbbbbbbCA
.......................................................A......A.............AbbbaaabbbccbbccbbBA
.......................................................AAAA...A..............AAAAAAaaAccccccccBA
........................................................cddAAAA....................AAaacccdcccAA
.............................................................a.......................AAaaAddcdAA
.......................................................................................AAAaAddAA
..........................................................................................AAaaaA
............................................................................................AAAA
]] },
    side_t20 = { 10, 41, light = [[
...aba
...bCb.....abbbbbbbbbbbbbbbbbbbbbbbbbbbbbbAAAA....AAC.A
.bAAeAACCCCC.bABCDDDDDDBAb.A......BCCCCBBBA..BEAAAAAAAAAAA
.CCCdEEGGHHHBa.ABCBBCABAaAbAbbbbbbbbbAAACCEEGHGFIHEBdecbCGA
..aEGGHIIIIIIIIIIIHGGEECCAdabbaa.aa...AABBBBCCGGHHHHHHGEECCa
.........................Acbcbaa..bbbbaaaa.AAACCCCCCCCCCBACab.abbbbbbaaaaa
.........................bccdccccccccbbbbbbaa.BBBAABBBAB.aAab.abbbbbbaaaaa
.........................bbbbddbbbbbcccbbbbbba.a.a..AAAAb...BbaA.aaaa.BBBB.....C
...............................aaabbbbbbbbbededdaaaaabbbbba.a..............a.BBA
..........................................Aa..a.A...bbabbb.a...............aaBCA
..........................................Aa..a.A...abbbba..a........a.....aaBCA
..........................................Aa..a.A....a..a....aBAbaB........aaBBA
..........................................Aa..a.A.............ba.abb.a....aaaAAA
..........................................Aa..a.A.............ba.abb.B....aa.A.A
..........................................Aa..a.A...................abbA.aaaA..A
..........................................Aa..a.A......................abbAB..aA
..........................................BAAAAAB.........................abbAaA
.............................................................................abA
]] },
    side_t22 = { 10, 41, light = [[
...bba
...bBb.....abbbbbbbbbbbbbbbbbbbbbbbbbbbbbb....a...AAB.A
.b..e..CCCCCB.BCDDDDDDDCBb.A......BDDDDCCCBAACEAAAAAAAAAAA
.CCCdEEGGHHHC.ABCCBBBACBA.c.bbbbbbbbb...CCEEGHGFIHEBdeccCFA
..aEGGHIIIIIIIIIIIHGGEECC.d.a..AA.AAABBBCCCCCDGGHHHHHHGEECCa.....BBBBBB
..........................cab..AAA.aa..A..ABBBCDDDDDDDCCAABab.abbBBBBBBaBBBBBBa
.........................bcbcbbbbbbbbaaaaa..AACCCBBCCCBB.a.ab.abbBbbbabaBBBBaBa
.........................bbbbddaaaaabbbaaa.aa.AAAAAABBBBbaa.Aba.aBbbAbbBBaaaaBaC
.............................aaaaabbbbbbbbaeeeddabbabbbbbbaaaa....AABBA.BaaCaBBA
........................................aaAa..a.Aaaabbabbb.a.a....Bdbbd.ABBABBCA
..........................................Aa..a.A...abbbba..b....bacddc.BAbbbbCA
..........................................Aa..a.A....aaaa....bB.bbbdccd..BdbbdBA
..........................................Aa..a.A.............ba.bbdddd.a.ccdcBA
..........................................Aa..a.A.............ba.ccdddd.badccdAA
..........................................Aa..a.A................ccebddAbadddd.A
..........................................Aa..a.A................bcbbbbabddbdd.A
..........................................BAAAAAB.......................bbbbbbbA
.............................................................................bbA
]] },
    side_vg15 = { 14, 39, light = [[
......cfe
....adecAccbbbbaaa..AAAABAAA..BAAAA.accccddddddeeeeeeed
...BAba.ABBCDDDABCCDBCCABAAaBCBBBBBAAccdd.acdbaAcaABCAbb
ACACECCFFFHHIIIHHGFFDECDDDCCBCAAAAADAcdd.abBBBAADDFFGFEb
A.bbEEFHHIIIIIIIIICCCBCCDDDDDBBAA.abaccdd.ac.BBCFFHHIIHb
....adcccccbbbGHGGBDDDDDDDDCCabbccdbccbdb.BcccBCDFFGGIHB
...............bacbDDADCBBAaa.abcbdb.ddda.CcddcaBACCDECBBCAA....AAAaA.A
................decDAcBBA.abcbccddddbedaa.Bdcdcadb.aBbadcdb.B..bbbbb.AAAABbbbaaa.aaaa
................ffeCABAAaabcccddeeedeccdcccded.dcb.a.Adedeeedcbccbbbaaa.AABBBBBCCCCCC
................acbAAA..a.abbcdeeeebbecA.dAgdcfbee..babdeeededdddcccba..AABDDDDDDEEEEE
......................................Aa.AC..........ffcCBbdeeeeeddccbaAABBBCCCCDDDEEE
......................................CCCBB.........d.e....A.Acdeeedddba..ABCCCDDDDDDE
.....................................aAAABA........ab.........A.bdedddccaa.ABBCCDDDDDC
.....................................A...........................bbddddcbbb.AABBCDDDDC
.....................................bbbba.........................Aaccccbbaa.AACCCCCC
....................................b....B............................baccbaa..AABBBBC
....................................daaaae..............................abdcb...AABBBC
....................................acbbbd.................................addb.A..AAB
...................................addcccd...................................adccba.AB
...................................edddddb......................................bdec.A
...................................daaaada.........................................bd
..................................cbbbbbf
..................................fccccce
.................................acddddd
.................................ddeeeeb
.................................dbbbbec
.................................ecccce
.................................addddf
...................................cefc
.....................................b
]] },
    side_vicker = { 4, 27, light = [[
........................................................................AA
.............AA.........................................................AA
.............AA........................................ACCACCCBBA.......AA
.............AA.......................................BaBBAAAAAAAA......AA
.............AA......................................ADA.........A......AA
.............AA........................................aaaaaaaaaaBA.....AA
.............AA...................................CA..b.B.a..aaB.b....A.AA
.............AA...................................ec...CA.......A..adfA.AA
.............AA......................................acA........cea..BA.AA
.............AA....................................AABC............aaBA.A.AAAAA............AA
.............AA....................................ABBCa.aa......a.aABA.A.....A.......ABCCAA.A
.............AA...............................AAAA.ABBC..a.......a.aABA.A.....A...ACCaaABB.A.A
.............AA...............................BCC.CABCCCCA.......a.aAC.ccdddddcbB..bbcba.Bc.bB
....AAAAAAAACDBAAAAAAAAABBBAAAAAAAAAAAAAAAAAAACCCAECBCEGGEDCBBBBBAA..Aaccdeeddcbh.abcdcba.aaaA
....Cd.ACECAFGGHGGHHIIHEAEEECCCCBAabccaccdccbaECCAGHHIIIIHHHEDEDGGDDACCBbccdcccbf.bcababa..aCC
AABA.fABDFEBGFHIIIIIIIIHADCECCCCBAabcaaccbccbaCAAAEEGEGGIIIHHHFEEBCBBABCC..a...daAbcdbaba..BBC
daCBAgCCEECBCBDHHIIIIIHEABAACCCCBAabccaccddbbd....CCC.CCCDDCBAabbb.Aa.BBCa.a...dcAabcdcbabAABC
............AAAA........A....CC...................a.a...BBAabbabbbcba.BBC..a...dcA.....B.BAACC
.........................AaBA.AABBBACBB.bcdbbdbb..aaa.a.ACCBBBBBAA...aabbbbcCaccbBAA...AB.ACFE
.........................Ba..cbABBBACBB.bcdbbdbb..aa.a.BBABA..abbcccdbbbcccchCccbCBBBABBB.BFED
.........................BCedbc..................A.aa.eBBBAA..aabbcccddbbcccCabba.CBBBBB..bbED
.........................BaAbcb..................AA..........AA.......AAAA........A....aa.bcDD
.........................A....A...................A..bBaegceB..Aa..aaA...AAABBeAhAAABaa.ba.ccc
.........................AA.A.A...................Ba.A.....AA..Aa..aA.........AAgA...AAAa..Bca
.........................AA.A.A...................Aa.B.......AAA.A.b.....................AACA
........................A.A.A.A...................AAgb..........AaaaA
........................AA..A.A.....................BbA.........Aea.B
........................AA..A.A......................ba..........Ac
.......................A.A..A.A......................Dc..........Aa.A
.......................AA...A.A.......................dD..........A.cA
.......................AA...A.A.......................AhAA.......AfAA
......................AAA...A.A..........................A........A
......................AA....A.A.......................AB
......................AA....A.A
.....................A.A....A.A
.....................AA.....A.A
....................A.......A.A
....................AAAAAA..A.A
......................AAAA..A.A
.........................A..A.A
............................A.A
............................A.A
............................A.A
............................A.A
............................A.A
............................A..AAA
............................A....A
............................AAAAAA
]] },
    side_zb26 = { 3, 23, light = [[

....................................................C.aed
................................................C.adgBeeeC
...............................................dfCdeeaaeeC
...............................................eeCbeeaaeeC
...............................................deBeeeaaeeB
...............................................deaaeeeBeea
...............................................beeBeebCeea
...............................................bebCeebCeeb
...............................................bedCfefCdeb
...............................................befCdedCdeb
...............................................aedCfedCdeb
...............................................aefCdedCeed
...............................................CeeBeeeCbed
...............................................CeeaaeeCbed
...............................................CfeaaeeAbef
...............................................CfgeBggaagg
...............................................CAaCCaaBBaa
.................................baaaaaa......Aedfggfgefea
BBCCEEEGGGHHHIIIIIIIIIHHHGGGEEECCdbbbbbea.....Addefffeddc
BBBDCBDEDEEHGFGGFFDDBBABaABedadaEBbbbbbbaaAaAA...CCCCCCCCC.CB
BBacAbacaBacCAbdabedefgfeefedfeeCdbbbbeeab.BABDDDCCfddddddEADEEECCCCCCC....................BCCCA
B.CCCCCCCCEEEEEEEEEEEEEEEEECCCCC.CCCC.CCCCCCCCC.CCC.ebbbbbIFIIIHHGGGEECCC.................AC.DDA
aa....................CCCCCCCCCCCCCCC..eeeeeeeeCaaEGbbbEEEIHIIIIIIHHGEECCCC..Bcdc..BCCCDCB..ADDA
.....................CfeeeeeeeeeeeeegeCcaaaaaaabggbEDDFFHHIcHIIHHGGGEECCCehhgfedcABDDDADDDCB.DDB
.....................Cdeeeeeeeeeeeeeeb.B.......CBBCB.CCCCCEfCEEECCCCCCC..dhhgffeea.CCAABDDCB.DDB
.....................CfeeeeeeeeeeeeeebCceeeeeeed..ceeeeeeeCfAC...........ehhgffeeca.B.ABCCC..AAC
......................dbbbbbbbbbbbbbba..caaaaaaccccaaaaaacCd.....................cb..BAABAAb.AAC
...................................CCC.CCCCCCC.....................................Aa.AA.abc.AAC
...................................deeeeeebbbbd.......................................Baabcd.AAC
.........................................eedggB...........................................cd.AAC
..........................................CCCb......................dd.......................AAC
....................................................................dgC....................BBBBB
....................................................................BfC.....................BAAB
.....................................................................d.......................CAB
...............................................................................................A
......................................................................d
]] },
    top_1917 = { 40, 39, light = [[

.....bb
.....aa


.....AA
.......C
....AAAC
....BBAD
....BBAD
.......D
....ee.C
.....e.D
.....e.b
.gh..f.a
.....e
.....e.A
.....f.a
.....eAA
....AAAb
....bbbb
....aaa

....AAA
......B
....ccc
....bbb
....cbbA
....bBAD
....DIIE
....AIBa
....AIBA
....AIB
....AIB
....AIA
....AGA
....AFA
....AFA
....A.A
....A.A
....AdA
.....dA
.....FA
.....fA
.....AA
]] },
    top_bar = { 41, 39, light = [[
....aa
.....A





....a.a
...aa..a
...c..Da
...c..Da
...c..Da
...c..Da
...C..DC
...c..Ca
...baCaa
...aaa.a
...aaB.a
aaa.adaa
aha.Ceaa
aaa.Ef.a
.....fA
.....fA
.....hA
...a.bAa
....DbAa
....CDAa
....DDAa
....EDAa
....EDAa
....FDAa
....ADA
....ADA
.....DA
.....AA
.....bA
.....eA
.....dA
.....b

.....b
....a
]] },
    top_boysRifle = { 38, 25, light = [[

a...CCB
.....a.bc

....a.DAe
.....abca
.....b....b
.....b....b
.....b....b
.....b....b
.....b....b
......b..b
.......da
.......c
.......bA
.......aB

....a.AA
...bdbaBfgc
..ehfbbBeggf
agggfbbBeggfc
cfggfbBBfggfb
afggfbBBfgggA
AfggfbBBfggfa
afggfbBBfgggh
ggggfbBBfggfc
cfggfBBbhhedb
..bhhgdAhh
..ahhdAdgea
...hhhgge
...ghgeee
...cdAEAc
....dAFAc
....dDBAe
....dCEAg
....dEHA
....dFHE
....dBCE
....bFHE
....bHIE
....bHIE
....bHIG
....bHIG
....bHIG
....bGIH
....AHIH
....AGIH
....AFIH
....AFIH
....AHIH
....AHIH
....AGIH
....AFIH
....AEIH
....AEIH
....ADHH
....ACHH
....ABHG
....bAFG
....bAFG
....bADE
....bfDE
....bf.E
....beAE
....becE
....dcCA
....cCFC
....dAEA
.adddAEAdd
..cccACAcc
..aa
]] },
    top_bren = { 40, 37, light = [[
....BA
...AeA
...AdA
.....A
....BA
....AA
....cA
...A.A
...BDDA
...feeC
...AAAA
..ffeef
..feeAA
..feeAf
..ffeAA
...Aeef
...ADef
...ADef
...ADAA
...ADAh
...ADA
...AAA
...fbbA
...AAAA
...AGA
...AHA
...AEA
...AEA
...AHA
...AHB
...AHB
...AIB
...AIB
...AIBA
..AeIGA
...AIBA
...DEBA
...AHB
...AHB
...AEA
...AEA
...AEA
...ACA
...ACA
...AbAA
...AbAA
....e
....AA
]] },
    top_chauchat = { 41, 34, light = [[
.aa..a
.a...a
.a...a
.a...a
.a.B.a
.aABBa
.aAAAa
.aAAAa
.a...a
.a.aaa
.a.aaa
.aaAA
.ahggc
.a...a
.abeAa
.abeAa
.abeAa
.addd
.addd
.abeA
.abcB
.ah.g
.agCe
.acCC
.acCC
.aABD
.aBED
.aBEF
.aBGF
.aCGG
.aCHG
..CHH
.bDII
.bDIIa
.bedda
.bedda
dbDIIac
dbDIIad
.bDIIa
.bDIIa
.bCHHa
.bCHGa
cb.GGac
...GA
...EA
...B
...B
.aeBc
..eBc
affccfa
aa....a
]] },
    top_fg42 = { 34, 41, light = [[
..........CC
..........ee
..........bb
..........aa
..........CB
..........BB
..........bb
........aADcD
........BE.EAa
........BB..AB

.........ccccE
.........ccccE
.........c..aE
.........a..bE
.gggggfE.ACB.D
.ggggfcE.BCCAD
.aaabbDB.ABBaD
........AbaacD
.........dccdD
.........ecceD
.........DDED
.........bAIE
.........bAID
.........bAID
.........cAID
........AcAIE
.........bAID
..........IIA
.........AIA
.........AIA
..........GA
..........EA
..........EA
..........EA
]] },
    top_g33 = { 38, 39, light = [[

.......cd
.......bb
.......Aa
.......bc
.......BB
......ABBA
.......aAA
......abaA
.......a.A
.........B
......ee
.......e
fd.....e
gfagg..g
fe.....e.A
.......e.A
.......dA
.......cA
.......bA
.......FA
......aIG
......aHIA
......AAAA
......AIGA
......ABBA
......aIIA
......AIEA
......EIIE
......FIIE
......aIAa
......AGA
......AEA
......AEA
......AaA
.......dA
.......FA
.......fA
.......AA
]] },
    top_g43 = { 40, 39, light = [[
....ba
....aa
....aa
....aa
....aa
....aa
..aaaab
..bB.aA
..bB..A
..bB.aA
..bbaab
..bbAAc
bbbaAhb
dfbahhb
..bahha
..baaab
..b.BAA
..bAdaA
..bAcaA
..bd.aA
..baB.A
..baE.A
..baF.A
..baE.A
..baE.c
..aaC
...aH
...aI
...aE
...aE
...aA
...ac
...ad
...ada
...aea
...aga
...baa
]] },
    top_g98 = { 38, 37, light = [[


.......aa

.......bb
.......cb
.......cc

......cabB
......bbaB
......A.AB
.......BBB
.........B
......ee.A
.......e.C
.......e.A
.f.gg..g.A
.......e.A
.......e.A
.......f.A
.......A


......a
......a.a
.......AA
......cGCA
......ABA
......aHIA
......ABBA
......FIIE
......GIIE
......AIB
......ABBA
......AfB
......AfB
......AfB
......AfA
......AfA
......AfA
......AfA
.......fA
.......fA
.......fA
.......AA
.......gA
.......AA
]] },
    top_irstg44 = { 40, 37, light = [[
...e..e

...e..e
...e..e
...ea.e
...ea.e
...ea.e
...ea.e
..edddd
..e...a
..e...a
..eaaaa
..ebaab
..ebaac
bbba.hb
dfbahhb
..eahha
..eaaaa
..aaaaa
..addaa
..ad.aa
..adaaa
..adEaa
..baEab
..baE.b
..baE.b
..baH.c
..aaB
...aH
...aE
...aE
...aEa
...a.a
...ada
...ada
...aca
...afa
...aga
...baa
]] },
    top_johnson = { 33, 39, light = [[

.............a







............Caaa
............Daaa
............Daaa
............Daaa
........ab..DaaB
....aa.dddd.Caaa
...a.dddccd.CaC
..bddcbC.Ba..C
.bccdaaAaC...db
..aaad.......da..a
...ab........AC..h
.............hE
............gBa
............eGH
............DBC
............eHI
............FBF
............eII
............FBI
............aII
............FCI
............aII
............FCI
............aII
............FBI
............aII
............FBF
............eIF
............eaI
.............b
.............b
.............b
.............b
.............b
.............a
]] },
    top_k98 = { 38, 39, light = [[
.......AA
.......cc
.......aa
.......B
.......ab
.......CC
......bbbB
......hggB
......gfgB
......dddB
.........C
......ee.A
.......e.C
ed.....e.A
gfagh..g.A
fe.....e.B
.......e.B
.......f.B
.......e.B
.......gAA
........AA
.......FE
.......EF
.......AA
......dECA
......AAA
.......HIA
......AIDA
......EIIE
......FIIE
.......IBa
......AIBA
......AIB
......AIB
......AIA
......AGA
......AFA
......AFA
......A.A
......A.A
......AdA
.......dA
.......FA
.......fA
.......AA
]] },
    top_m1 = { 42, 39, light = [[
..aCDa
..a..a
..a..a
..a..a
..a..a
..a..a
..a..a
..a..a
..abBa
..aa.a
..aa.a
..aBCb
c.aBBa
..aB.a
..aB.a
..aB.B
..aBBB
..D..D
..D..D
..D..D
..D..D
..D..D
..D..D
..D..D
..D..D
..D..D
..BHFH
..BIEH
..BHDH
..BHCH
..BHAG
..aGaG
..aFcF
..aFdF
...DfF
...BgF
...aeD
...aa
]] },
    top_m1919 = { 39, 44, light = [[
.....AAA
...Dddb.cBA
...aeeedeeB
...cfgfffeC
...egghffgC
...fhhghhfC
...egghgggC
...dggfegeC
...bffdefdB
...Ceedcb
......AA
.A...ABB.A
Bhhe.BBCBB
.AA..BEBBC
.....CcDAB
.....AEbDE
.....CACbC
.....aeGHC
.....ccDAD
.....bDIDB
.....dgEGB
.....deGIE
.....eAFDE
.....eFICE
.....dcGIE
.....cdIIF
.....aFHHD
.....AGIIG
.....bbIIF
.....A.IIE
.....C.IIF
.....D.HGF
.....DECGF
.....CDGGE
.....BEGFB
......AAA
]] },
    top_m1941 = { 42, 39, light = [[



....C
...CC
...CC
...CC
...CC
...aC
....A
....A
...CDa
bA.CD
...CA
....B
...CC
..dC.b
.ad..b
.ada.A
.adaaA
.adaaE
..baaE
..BaaB
..BaaB
..BaaB
..BaaB
..CIIH
..CCIC
..CIIH
..CCIC
..CHIH
...CIC
...GIG
...CHC
...DH
...DF
...aD
...aD
...aD
]] },
    top_m1A1Carbine = { 42, 39, light = [[
.cCDc
.c..c
.c..c
.c..c
.c..c
.c..c
ccdcc
he.Cc
cccCc
.ccBc
.ccAc
.cc.c
.c.c
.c.b
.cC.C
.cFAC
.cFBF
..HFH
..IGH
..IHI
..IFI
..IEI
..ICI
..IaH
..HdH
.cFeF
.cFfF
...gF
...fC
..bba
]] },
    top_m1Carbine = { 42, 39, light = [[
.cCDc
.c..c
.c..c
.c..c
.c..c
.c..c
ccdcc
he.Cc
cccCc
.ccBc
.ccAc
.cc.c
.c.c
.c.b
.cC.C
.cFAC
.cFBF
..HFH
..IGH
..IHI
..IFI
..IEI
..ICI
..IaH
..HdH
.cFeF
.cFfF
...gF
...fC
..bba
]] },
    top_m1CarbinePara = { 42, 39, light = [[
.cCDc
.c..c
.c..c
.c..c
.c..c
.c..c
ccdcc
he.Cc
cccCc
.ccBc
.ccAc
.cc.c
.c.c
.c.b
.cC.C
.cFAC
.cFBF
..HFH
..IGH
..IHI
..IFI
..IEI
..ICI
..IaH
..HdH
.cFeF
.cFfF
...gF
...fC
..bba
]] },
    top_m1Shorty = { 42, 39, light = [[
..aCDa
..a..a
..a..a
..a..a
..a..a
..a..a
..a..a
..a..a
..abBa
..aa.a
..aa.a
..aBCb
c.aBBa
..aB.a
..aB.a
..aB.B
..aBBB
..D..D
..D..D
..D..D
..D..D
..D..D
..D..D
..D..D
..D..D
..D..D
..BHFH
..BIEH
..BHDH
..BHCH
..BHAG
..aGaG
..aFcF
..aFdF
...DfF
...BgF
...aeD
...aa
]] },
    top_m2A1Carbine = { 42, 39, light = [[
.cCDc
.c..c
.c..c
.c..c
.c..c
.c..c
ccdcc
he.Cc
cccCc
.ccBc
.ccAc
.cc.c
.c.c
.c.b
.cC.C
.cFAC
.cFBF
..HFH
..IGH
..IHI
..IFI
..IEI
..ICI
..IaH
..HdH
.cFeF
.cFfF
...gF
...fC
..bba
]] },
    top_m2Carbine = { 42, 39, light = [[
.cCDc
.c..c
.c..c
.c..c
.c..c
.c..c
ccdcc
he.Cc
cccCc
.ccBc
.ccAc
.cc.c
.c.c
.c.b
.cC.C
.cFAC
.cFBF
..HFH
..IGH
..IHI
..IFI
..IEI
..ICI
..IaH
..HdH
.cFeF
.cFfF
...gF
...fC
..bba
]] },
    top_m2CarbineA1 = { 42, 39, light = [[
.cCDc
.c..c
.c..c
.c..c
.c..c
.c..c
ccdcc
he.Cc
cccCc
.ccBc
.ccAc
.cc.c
.c.c
.c.b
.cC.C
.cFAC
.cFBF
..HFH
..IGH
..IHI
..IFI
..IEI
..ICI
..IaH
..HdH
.cFeF
.cFfF
...gF
...fC
..bba
]] },
    top_m3 = { 39, 48, light = [[
.....AA
.....BCB
.....daD
....AeeE
...AAghD
.agBAhhD
....AhhC
....AfeE
....AfCG
....AAGI
....AGIH
....ACDD
.....ABA
.....AB
.....AA
.....AA
.....AA
]] },
    top_m38 = { 43, 39, light = [[
cbbc
dbbc
daac
daac
d..c
d..c
cAAc
eAAc
cAAc
dBBc
c..c
d...e
d..Ce
c..C
cEGC
cGIF
.HIH
.IIH
.HII
.III
.III
.HIH
.FIH
cGHF
cBGF
cBGC
caB
.CD
]] },
    top_mas36 = { 40, 39, light = [[
.....dd
.....dd
.....dd
.....dd
.....dd
.....CC
....ACCB
....AdAB
.....d.B
....AdAB
.......C
.gh.ee.A
.....e.A
.....e.A
.....f.A
.....e.A
.....e.B
.....dAA
.....bAA
.....aAA
.....GA
....AIG
....edd
....AAAA
....BIGA
....AAAA
....feeA
.....eDA
....fddE
....DIIE
.....IA
....AHA
....AFA
....AEA
....A.A
.....dA
.....FA
.....fA
.....AA
]] },
    top_matchGarand = { 42, 39, light = [[
..cCDc
..c..c
..c..c
..c..c
..c..c
..c..c
..c..c
..c..c
..cc.c
..bc.c
..ccac
..c.Bc
d.c.Ac
..c.bc
..ccac
..ccac
..c.cc
..D..D
..D..D
..D..D
..D..D
..D..D
..D..D
..D..D
..D..D
..D..D
...HEG
...HDH
...ICH
...IAH
...IaH
...IcH
...HEH
...GDG
...ECI
...BbH
...BdG
...BfG
....fE
....hE
....hB
...cgB
]] },
    top_mg15 = { 38, 40, light = [[
......aAAA
.......AAA
.........A
.........A
.......ccA
.......AAA
.......AA
.......AA
.......AA
.......ec
.......AA
.......ec
.......ADAa
......fghh
......feeh
......fgehA
......fgehA
......ggehAff
......ggegAff
......feehA
abbcc.fcbh.ccbba
abbcc.feghAccbba
abbbcc.EGD.cbbba
abbbccAedEBcbbba
aabbbcAedEBbbbaa
......AEEG
......AGEG
......AEHG
......DbGI
......DGII
......DHII
......DIII
......DEII
......DEII
......DIII
.....fDIIIc
.....fDEIIc
......DbHI
......AGGI
......AGEG
.....fAbEGe
.....fAeEEe
......AEdE
......AEdE
......AgfD
......ADED
.......CC
]] },
    top_mg34 = { 38, 37, light = [[
......BA
.....AeA
.....AdA
.......A
......BA
......AA
......cA
.....A.A
.....CEEA
.....feeD
.....AAAA
....ffeef
....feeAA
....fff.gADCBBBBB
....fffAAABC.AA.B
.hhAffffeABC.AA.B
.hhAfffeeABC.AA.B
.dd.ffffeABC.AA.B
....fffAAABC.AA.B
....fff.gADCBBBBB
....ffeA
.....AAA
.....feeA
......AAA
.....ADA
.....AaA
.....AaA
.....AaA
.....AaA
.....AaA
.....ADA
.....ADA
.....AGA
.....AAAA
....AfFaA
.....AAAA
.....AHBA
.....AIB
.....AIB
....AAIBAA
...eeAIBDe
....AAIBEA
....AAIBEA
....AAIBEA
....AAIBEA
....AAIBFA
....AAIBF
....AAIBF
....AAIBF
....eAIAaA
.....AAAA
...eBEHGEe
.....AAAA
.....AFA
.....ADA
.....AAA
.....eaaE
.....AAAA
.....AEA
.....AAA
]] },
    top_mg42 = { 37, 40, light = [[
.......a
.......c
.......a



.......A


.....gfff
.....gfff
.....a..A
......fh
......fh
......fh
......fh
......fh
......fh
......dh
b.....A.A
g....fcfg
g....cBcg
g....cBcf
gb..AAAdg
...DFHFag
....AaHFc
......AAA
......DIA
.....AEIA
.....AEIA
.....AEIA
.....AEIA
.....AEIA
.....AEIA
.....AEIA
.....AEIA
.....AEIA
......bHA
......bHA
......bHA
......eGA
......DF
.....AAAD
......cB
......aE
]] },
    top_mp40 = { 39, 41, light = [[


.......g
.......h
.......h
.......C

.....abC
.....ac.C
......edA
.....bgeA
.....Bgec
.....D..f
.....D..g
.....c.Ac
.....d.A
.....c.AD
.....bcFGA
......gFIA
.....BcHIA
.....CCIIA
......ABBA
......CIA
......FHA
......CFA
......ACA
.......cA
.......aA
.......D
]] },
    top_mp41 = { 39, 32, light = [[
.......A
......AAA
......AAA
......AAA
......a.a
......a.a
......a.a


......aaa
......BaB
......BaB
......BaB
......BbB
......bbb
.....a
.....b.Aa
.....be.D
.....bebD
.....cfdE
.....ag.E
.aa..H..g
.aa.AH..g
.....d.AE
.....e.AH
.....e.AH
.....deII
.....chFI
.....aeHI
......AII
.....a.AA
.....aaIA
.....aCCA
.....aBdA
.......fA
.......fA
.......fa
.......Ba
......aa
]] },
    top_pistol = { 0, 0, light = [[
...AAA
...CC..a
...CC..a
...AAA
]] },
    top_ppsh41 = { 100, 100, 40, 39, [[
...:<;X
...<qU:
...<Ut:
...<Ut:
...<Ut:
..)<UU:
..Y<UU:
..+GUt:
..YWUt:
..)<Ut:
...<UU:
...<iq:
...<Wi:
.._<HGZ_
:<<KW><<;X
<>G<G?H?/;
;?><G?H/~H
X;<KW?<HHX
.._<GJ:_
...<G/:
...<>~=
...<>~=
...<G/:
...<W?:
...<H>:
...<HG(
...X<;X
]] },
    top_pz39 = { 40, 27, light = [[
..dddd
..cccc
..bbbb
..dddb
..cccc
..bbbb
..aaaa

..AAAA
..BBBB
..CCCC
..BCCC
..CACC
..BBBC
..BBBC
..aaaa
..ec.c
..gc.c
..gc.c
..gc.c
..gdc.ccf
..gdc..cf
..gc.c
..gc.c
..g..c
..hged
bhheef
.hhhhh
.hhfh
.ddaa
..dDE
.aCBd
...BD
...DF
...DG
...AC
...EG
...FI
...GI
...FI
...GI
...FI
...GI
...GI
...GI
...FI
...EI
...HI
ff.GI.ef
fd.FII.f
fd.EII.f
ff.EI.ef
...DH
...CH
...BG
....G
...aE
...aE
...aC
..cEHF
..cFHF
..cFHC
..cCFC
..cCFC
..cBEC
..caD
..caD
..cbB
....C
]] },
    top_scopedEnfield = { 40, 39, light = [[
.....A
.....BB
.....BB
.....AA
.....AA
.....AA
....AAAC
.......D
.......D
....a..D
.......E
....ee.C


agh




....a
....e.A
....d.A
....dAA
....cAA
....cbb
....baa
....bbbA
....dadA
....cccE
....d.cE
.....IAa
....AIBA
....AIB
....AIB
....AIA
....AGA
....AFA
....AFA
....A.A
....A.A
....AdA
.....dA
.....FA
.....fA
.....AA
]] },
    top_scopedGarand = { 42, 39, light = [[
..b..b
..c..b
..c..b
..c..b
..cABb
..cBBb
..cBBb
..cBBb
..bcbb
..bb.b
..bb.b
..bABc
c.bAAc
..ca
..ca
..ca
...a
...a
...a
...a
...aA
..aaA
..a.B
..a.BB
..aaaa
..aaaa
..aa.a
..AHEH
..AICH
..AIBH
..AIaH
..AIbH
..AHEH
..AGEG
...ECI
...CbH
...CcG
...CfG
...AfE
...AhE
...AhC
...bgC
]] },
    top_scopedK98 = { 38, 39, light = [[
.......BB
.......bb
.......A
.......CB
.......A
......aDDa
.....a...C
.....agffC
.....agfgC
.....acccD
.....aa..D
.....aa..a
.....a..aa
gfaa..abaa
hhdhhbbccb
ggaa.cbccd
aa...cAAcc
.....da.Ab
.....dbB.b
.....dbCCa
.....c.CCa
.....bACCb
.....bbaaa
.....a
.....afAb
.....a.AA
.....aAGH
.....abIC
......CIHC
......DIHC
.....abIAc
.....a.IA
.......IA
.......HA
.......HA
.......EA
.......DA
.......DA
.......dA
.......dA
.......f
.......f
.......D
.......g
......a
]] },
    top_scopedSpringfield = { 40, 39, light = [[
....aEDa
....aBBa
....aDCa
....aEDa
....aDCa
....aEEa
...aCCCD
...afeeE
...aedeE
...a.a.E
.aaaaaaaaaa
.aaaaaaaaaa
...aaaaaa
aaaaaaaaa
fhhaaaaaa
aaaaaaaaa
...aaaaaa
...aaaaaa
...aaaaaa
...aaaaaa
...aaa.aa
.aaaaa.aaaa
.aaaa..aaaa
...aA..a
...aABAa
...a.baa
...acdd
...adde
...aeddA
...a.IGA
...adIAe
...a.HA
.....HA
.....GA
.....FA
.....BA
......A

.....f
.....f
.....h
....ah
....aa
....ah
....a
]] },
    top_shotgun = { 42, 43, light = [[

.ccccc
.ccccc
.ccccc
.ccccc
.ccccc
.c...c
.ccccc
.BBBBB
..AD
...bB
..AbC
BB.eCB
BBceCB
BBceAB
BBbdCB
BBdaEB
BBbaEB
BB.BFB
BBbcIB
BBAeIB
.BCaIB
..aDIA
..FFA
..HHA
..FHA
..FHA
..FFA
..EEA
..EEA
..EE
..DD
]] },
    top_slamShotgun = { 42, 43, light = [[
aa...aa
acccccb
ac...cb
a.....b
a.....b
a.....b
a.....b
a.....b
aea..da
..abaa
..aaAa
aabbA.a
ee.dAab
ddbeBab
ddcdCab
ddbcE.b
dddbD.b
dacbFCb
daADHCb
daaEHCb
dabGIEb
da.HIEb
a.BHI.a
.aFIA
.aGIA
.aFIA
.aFGA
.aEG
.aCF
.aCF
.aBC
.aaa
]] },
    top_springfield = { png = "iVBORw0KGgoAAAANSUhEUgAAAGQAAABkCAYAAABw4pVUAAADtUlEQVR42u3by24bVRwG8O+c8YxtJbQRgaa+hEsSQdICdYJYlCIBKyTEAyDEnodAPAKLPgCrbrsoC8SaDRVCSCBUEoXeXNKLCE08N8+ZmTPzZ4GwlD5Ajm19v513R/r8/f/HYxsgIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiKaamrWDnzlys6N7sqZt+uqVmFcPNrbP3j/4OAgm5dA9KwdWMrx9kfb7f7l1xo9lPE7QRA8N08NmblAbFVP2qAVoLUOGIjTQDCezFuloLX2GYhDdS0yObwGgLzJQBy5eHFjvftCe/D/68V2A0p5lxmII1UlX6x3FyZnXlpoQGt8wEAcaWi8e3axMXkd+BqeVpsMxFUgDdV59oOT76lz8xRIY6bePRrNcV5h+CRDmpUwZQ2lVIuBOGIK5Df/FKysLAEAHj+8B4hUDMTVlVfwdG3t1bWd7QE8z8O3Nw6Rp2nBHeLOkYggMwb91T6CZhOiULAhp+jCmxc+C4Lg06zIvlTWqvE4Q5KmCMMYIoK6ZiCnqt9f/Xrw1uD8z7/89Em321FVVSGOUxwfj1BVApH5CsSb9gO22i177/7dFzNjPn/88MHLSvuvLCwsIAgCDIf3kcTx8PDw6Bs25JTc+v3WVQBXAWBza+OroihgjEEURaiqGgLhUoe7b9MUAPi+jzAMYatq7kbWTF17RURbaxHHMSCALS0ABuKuIQq6KApEowgCoLaGgbgeWW2vRFUcw+QWy4sKSSIMxFkgWukPL53FG6938Nejf7A/jDB8Ai51dw0RfXKnYO5Glp61HYKTz7agFAwDcXbNUupkIAIRZAxkWhpSC5RSDMRZQZ7ZIbWADXHbEOUDQGnLSUMAyXjtdcRvLuJ23MOdXwGlzqFoLaHd3jcMBK5+BmSPsmQEpQBbCUxeohIZc2Q5YrLsj9UzId7brLDzkoFfHsKMszvg3xHc2Npa+xjK/67b7SEzBkdP//5tb/f2DoCaDXFgd/fu91D6h8HgEnr9HqT2rs1TGDO3Q/57Ai8PNjbWkaQpoGExZ2bu1+8Q2OXl59FsNSEiJQNxf+JyFEbIMgMNzYZMwcyyozCCMQaihIFMweMTG0URTJ5DwJHl/p4uyiZJgiLPoYUjaxqUcZIgzwuIZkOmYoekcYKiKCDCHeLcSmelPQpHUFqhc77TnrdAZu2DIbI0SxteA2VpYUyWMxDHoihKPa+B0pZIkjhkII55yrsZxeH1qq72xvH4RxAREREREREREREREdFM+ReqCaZJ/upAJgAAAABJRU5ErkJggg==" },
    top_sten = { 35, 38, light = [[

...........h
...........h
...........hC
...........hC
...........hC
...........hC
...........hC
...........hC
...........hC
...........hC
...........hC
...........hC
.........c.C.a
.........chfda
.........cfeBa
.........ceDBa
..........eDEa
..........cFEa
cdddcFIICeghea
cdddeBIIBeghfa
.....aaacCHGBa
........baHHBa
........baHGBa
........baFFBa
........beHHAa
........beIECa
........b.FEc
..........CF
...........C
...........C
]] },
    top_stenMKVI = { 35, 38, light = [[
..........CCC
..........CgC
...........gC
...........gC
...........gC
...........gE
...........gE
...........gE
...........gE
...........gE
...........gE
...........gE
...........hE
...........C
..........gg
..........gg
..........gg
..........ggC
..........fgC
.aaaa.EC.a.h
.aaaa.EE.a.h
.........Cee
.........CbeC
.........CbbC
.........CbbC
.........EGHC
.........EIIE
.........EIIE
..........HI
..........II
..........II
.........a..a





.........a..a
.........eEGE
.........eEEE
.........eCEC
.........eCBC
.........eCBb
.........ebfb
.........ebfb
.........ebfb
.........ebgb
]] },
    top_stg44 = { 40, 37, light = [[
...e..e

...e..e
...e..e
...ea.e
...ea.e
...ea.e
...ea.e
..edddd
..e...a
..e...a
..eaaaa
..ebaab
..ebaac
bbba.hb
dfbahhb
..eahha
..eaaaa
..aaaaa
..addaa
..ad.aa
..adaaa
..adEaa
..baEab
..baE.b
..baE.b
..baH.c
..aaB
...aH
...aE
...aE
...aEa
...a.a
...ada
...ada
...aca
...afa
...aga
...baa
]] },
    top_svt40 = { 40, 38, light = [[
....a..a
....a
....a
....a
....aAA
....aAA
....a
...aa..a
...a.AAD
...aACAD
...a.AAD
...a...D
...agg.C
...a.g.C
cec..gaC
cec..h.C
...a.g.C
...a.g.C
...a.g.C
...a...C
...aaaaC
...abbbC
...ac.c
...adbb
...acbc
...a.AA
....dHH
....bIH
....AII
....bIIC
.....IIC
....BIHc
...aaIH
....AIH
....bGG
.....eA
.....f
.....C
.....h
....a
]] },
    top_t20 = { 42, 39, light = [[
..c..c
..c..c
..c..c
..c..c
..cABc
..cBBc
..cBBc
..cBBc
..cccc
..bc.c
..ccac
..c.Bc
d.c.Ac
..c.bc
..ccac
..ccBc





...aa
..aaaa
..aaaa
..aaaa
..baab
..aa.a
...HDH
...ICH
...IAH
...IaH
...IcH
...HEH
...GDG
...ECI
...BbH
...BdG
...BfG
....fE
....hE
....hB
...cgB
]] },
    top_t22 = { 42, 39, light = [[
..c..c
..c..c
..c..c
..c..c
..cABc
..cBBc
..cBBc
..cBBc
..cccc
..bc.c
..ccac
..c.Bc
d.c.Ac
..c.bc
..ccac
..ccBc





...aa
..aaaa
..aaaa
..aaaa
..baab
..aa.a
...HDH
...ICH
...IAH
...IaH
...IcH
...HEH
...GDG
...ECI
...BbH
...BdG
...BfG
....fE
....hE
....hB
...cgB
]] },
    top_vg15 = { 43, 38, light = [[

aaa
aaa
a
aAA
aAA
aBB
.CC
hCCh
.BB
aCC
aAA
aBBCbd
aBBC
aBB
.aaC
.aaC
.aaE
.aaE
hbbe
.bbG
.bbG
.bbH
CbbH
CeeH
CeeH
CfeH
CGIH
CGIH
.EIH
.BGG
.BFG
.cEE
.dBE
.dcC
.CE
]] },
    top_vicker = { 38, 34, light = [[
.....aB
......f
......d
....aa
....aaB.a
....aaA.a
....aac.a
....a...a
....adA
...aahhhca
...aa....a
...ahhhhha
...ahhh..a
...afbbbfa
..abcbbbaba
.aabccbbbbaa
.aaabbaabaaa
aaaaaa..aaaaa
aaaabababaaaa
aaaaccAAbaaaa
aaaacdc.baaaa
.aaabcdAaaaa
.aaaa...aaaa
..aaa....aa
....efaac
....cf..c
....ceEAE
....edEEc
....dcEEb
....d.AAd
....d.AA
.....aII
....cDIIC
....cEIIC
....bEIIC
...acEIIba
...abFIIaa
...abCIIaa
....b.AAa
....a.AA
.....DII
....aCIH
....aCHG
....aAGG
....acBB
....acBB
....ab.a
....aa.a
.....aa
.....a

.....b
]] },
    top_zb26 = { 41, 39, light = [[

....AfA
....AeA
....AaA
....ACA
.....DA
.....DA
.....A
.....AA
...A.AA
...AADD
...Aba.A
...AdedA
...AffeA
...AgffA
...AAAA
.....AAA
....AggA
....Aeg
.h.AAeg
...AGegA
.....AAAA..Aa
.....hA...ABb
.....AA...B
....AhA..A.b
.....AA
....AhAIIEb
....AABID
....AGB
....ABB
....AGB
....ABB
....AEB
....ABA
....ACA
....AAA
....A.A
....ABA
....ADA
....AEA
....AEA
....dAAA
]] },
}

local colors = {
    ["#"] = "171b1b", ["0"] = "272d2d", ["1"] = "364244", ["2"] = "506163",
    ["3"] = "798a86", ["4"] = "acb5a6", ["5"] = "35291f", ["6"] = "533b29",
    ["7"] = "745036", ["8"] = "976d49", ["9"] = "b2865c", a = "51402a",
    b = "795c37", c = "a37e4b", d = "434838", e = "666b4d", f = "8c9167",
    -- PPSh: neutral steel and warm walnut from side_tommy; black-edged olive from top_tommy.
    K = "000000", H = "121212", G = "333333", I = "4a4a4a", J = "717171",
    L = "919191", M = "c9c9c9", N = "e4e4e4", O = "1c130e", P = "2b1d15",
    Q = "39271c", R = "463026", S = "563a2b", T = "6e4b37",
    U = "4e4a33", V = "696345", W = "1a1811",
    x = "33333380", y = "33333340", z = "333333bf",
    X = "00000080", Y = "00000040", Z = "000000bf",
    -- Intermediate edge coverage and material shades for the PPSh at native resolution.
    ["!"] = "33333310", ["@"] = "33333325", ["$"] = "33333358", ["%"] = "33333368",
    ["^"] = "33333398", ["&"] = "333333aa", ["*"] = "333333d7", ["("] = "333333ef",
    [")"] = "00000010", ["_"] = "00000028", ["+"] = "00000068", ["="] = "00000098",
    [":"] = "000000ac", [";"] = "000000d7", ["<"] = "000000ec", [">"] = "3f3f3f",
    ["?"] = "5e5e5e", ["/"] = "818181", ["~"] = "b5b5b5", [","] = "d6d6d6",
    ["i"] = "241a14", ["j"] = "322219", ["g"] = "402b21", ["h"] = "4e3528",
    ["l"] = "61432f", ["m"] = "33271e35", ["n"] = "35271f76", ["p"] = "382b21e5",
    ["q"] = "45413a", ["r"] = "343127", ["t"] = "5d583c",
}
local palette = {}
for key, hex in pairs(colors) do
    palette[key] = { tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255,
        tonumber(hex:sub(5, 6), 16) / 255, (tonumber(hex:sub(7, 8), 16) or 255) / 255 }
end

local art = {}
local cache = {}
local stockAliases = {
    top_m1CarbinePara = "top_m1Carbine", top_m1A1Carbine = "top_m1Carbine",
    top_m2Carbine = "top_m1Carbine", top_m2A1Carbine = "top_m1Carbine",
    top_m2CarbineA1 = "top_m1Carbine", top_m1Shorty = "top_m1",
    top_irstg44 = "top_stg44",
}
function art.stockName(name)
    return stockAliases[name] or name
end

local brightness = { h=-40, g=-32, f=-24, e=-18, d=-12, c=-8, b=-5, a=-2,
    A=2, B=5, C=8, D=12, E=18, F=24, G=32, H=40, I=52 }
local function loadStock(name)
    local path = "sprites/" .. name .. ".png"
    if love.filesystem.getInfo(path, "file") then return love.image.newImageData(path) end
end

local function shadeStock(sprite, pixels)
    local w, h = pixels:getDimensions()
    local y = sprite[2]
    for row in sprite.light:gmatch("([^\n]*)\n") do
        if y >= h then break end
        for i = 1, math.min(#row, w - sprite[1]) do
            local step = brightness[row:sub(i, i)]
            if step then
                local x = sprite[1] + i - 1
                local r, g, b, a = pixels:getPixel(x, y)
                -- Limit the offset once for all channels so steel stays neutral,
                -- colored wood retains its hue, and the native alpha is exact.
                local delta = math.max(-math.min(r,g,b), math.min(1-math.max(r,g,b), step/255))
                pixels:setPixel(x, y, r+delta, g+delta, b+delta, a)
            end
        end
        y = y + 1
    end
end

function art.get(name, readPixels)
    local sprite = sprites[name]
    if not sprite then return nil end
    if not cache[name] then
        local pixels
        if sprite.png then
            local bytes = love.data.decode("string", "base64", sprite.png)
            pixels = love.image.newImageData(love.filesystem.newFileData(bytes, name .. ".png"))
        elseif sprite.light then
            pixels = (readPixels or loadStock)(art.stockName(name))
            if not pixels then return nil end
            shadeStock(sprite, pixels)
        else
            pixels = love.image.newImageData(sprite[1], sprite[2])
            local y = sprite[4]
            for row in sprite[5]:gmatch("([^\n]*)\n") do
                for x = 1, #row do
                    local color = palette[row:sub(x, x)]
                    if color then pixels:setPixel(sprite[3] + x - 1, y, color[1], color[2], color[3], color[4]) end
                end
                y = y + 1
            end
        end
        cache[name] = love.graphics.newImage(pixels)
    end
    return cache[name]
end

-- Keep the original Images in the same restore table as the soldier bodies.
function art.swap(saved)
    for name in pairs(sprites) do
        local original = rawget(_G, name)
        local replacement = original and art.get(name)
        if replacement then
            if not saved[name] then saved[name] = original end
            replacement:setFilter(saved[name]:getFilter())
            _G[name] = replacement
        end
    end
end

soldierWeaponArt = art
return art
