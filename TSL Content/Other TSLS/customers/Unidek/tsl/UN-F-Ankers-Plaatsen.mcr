#Version 7
#BeginDescription
Doel:
Deze TSL plaatst F-Ankers op vooraf, aan de hand van de maximale h.o.h. afstand en de beginafstand, berekende plekken onder de muurplaat. Elk F-Anker is een aparte TSL met een grippoint. Welk F anker wordt gebruikt wordt bepaald door de tekenaar.
LET OP. Voor Muurplaten en Knieschotten gelden andere regels dan bijv voor Gootlatten; Goot latten horen bij een element terwijl knieschotten en Muurplaten doorlopen over verschillende elementen totdat ze een hoek (in bovenaanzicht) tegenkomen. De F ankers zijn aan zo’n doorlopende muurplaat gerelateerd.
 
Variabelen in OPM:
- Type (welke ankers moeten geplaatst worden?)
- Afstand tot aan rand (default 300 mm)
- Hart op hart afstand (default 800 mm)
- Teken F-Anker of kruis.

Werking
Deze TSL wordt automatisch ingevoegd door UN-Master, maar kan echter handmatig ingevoerd worden.
Bij handmatig invoegen dienen de volgende handelingen uitgevoerd te worden:
Selecteer één of meerdere elementen. De TSL wordt uitgevoerd op de geselecteerde elementen.







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2004 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 040723
* Change:  First revision
*
*/

Unit(1,"mm");

//Type of anchor.
String arSType[] = {"F-Anker 100 hoog", "F-Anker 200 hoog", "F-Anker 300 hoog"};
int arNType[] = {1, 2, 3};
PropString sType(0, arSType, T("Type"),0);
int nType = arNType[arSType.find(sType,0)];

PropDouble dEdge(0, U(300), T("Distance to edge"));

PropDouble dCentreSpacing(1, U(800),T("Centre spacing"));

String arSMp[] = {T("F-Anker"),T("Cross")};
int arNMp[] = {TRUE, FALSE};
PropString sMp(1, arSMp, T("Draw F-Anker or cross"),0);
int nMp = arNMp[arSMp.find(sMp,0)];

if(_bOnInsert){
  // the constructor of PrEntity requires a type of entity. Here we use Element()
  PrEntity ssE("\nSelect a set of elements",Element());
  // let the prompt class do its job, keep requesting, until escape or nothing selected
  while (ssE.go() && (ssE.set().length()>0)) { 
    Entity ents[0]; // the PrEntity will return a list of entities, and not elements
    // copy the list of selected entities to a local array: for performance and readability
    ents = ssE.set(); 
    // turn the selected set into an array of elements
    for (int i=0; i<ents.length(); i++) {
      // The ents (but also the ssE.set() is an array of type Entity. An Element is always an Entity, but an Entity is not necessarily a Element.
      // So in order to append them to a list of elements, the entity needs to be turned into an element. This is called casting. The entity,
      // if allowed, can be casted into an element. To cast, you need to use the (type) operator.
      Element el = (Element)ents[i]; // cast the entity to a element    
      _Element.append(el);
    }
  }
  _Map.setString("Insert", "TRUE");
//  showDialog();
}

if(_Element.length()==0){ eraseInstance(); return; }

if(_bOnElementDeleted){eraseInstance();return;}

if(_Map.getString("Insert") != "TRUE"){return;}
//array for beams where F-Ankers should be applied on.
Beam arFBm[0];

//Properties of TSL.
String strScriptName = "UN-F-Anker"; // name of the script

//Loop over all elements and store beams with specific beamcode.
for(int i=0; i<_Element.length(); i++){
  Element el = _Element[i];
  CoordSys csEl = el.coordSys();

  //Remove existing UN-Boring TSL's on the current element.
  TslInst existingUnFAnkers[] = el.tslInst();
  for(int j=0; j<existingUnFAnkers.length(); j++){
    if( existingUnFAnkers[j].scriptName() == strScriptName ){
      existingUnFAnkers[j].dbErase();
    }  
  }

  //beams of current element.
  Beam arBm[] = el.beam();

  // select beams which F-Ankers should applied on.
  for(int j=0;j<arBm.length();j++){
    if( arBm[j].beamCode() == "MP2A" ){
      arFBm.append(arBm[j]);
    }
  }
}

//Join beams if possible.
//Extreme points of original beam
Point3d ptMinI;
Point3d ptMaxI;

//extreme points of beams to check.
Point3d ptMinJ;
Point3d ptMaxJ;

//Array of joined beams
Beam arBmJoined[0];

//Loop over all beams with specific beamcode and join them if possible.
for(int i=0; i<arFBm.length(); i++){
  //conttinue if beam is invalid
  if( !arFBm[i].bIsValid() ) continue;
  int nJoin = FALSE;
  arBmJoined.append(arFBm[i]);
  arFBm[i] =  Beam();

  //ptMin and ptMax of beam I
  ptMinI = 	arBmJoined[arBmJoined.length() - 1].ptRef() +
			arBmJoined[arBmJoined.length() - 1].vecX() * arBmJoined[arBmJoined.length() - 1].dLMin();
  ptMaxI = 	arBmJoined[arBmJoined.length() - 1].ptRef() +
			arBmJoined[arBmJoined.length() - 1].vecX() * arBmJoined[arBmJoined.length() - 1].dLMax();
  for(int j=0; j<arFBm.length(); j++){
    //conttinue if beam is invalid
    if( !arFBm[j].bIsValid() ) continue;
    //check if beam i and j are on the same axis. If not --> continue.
    if( abs(arBmJoined[arBmJoined.length() - 1].vecY().dotProduct(arBmJoined[arBmJoined.length() - 1].ptCen() - arFBm[j].ptCen())) > U(0.5) ) continue;
    //ptMin and ptMax of beam J
    ptMinJ = arFBm[j].ptRef() + arFBm[j].vecX() * arFBm[j].dLMin();
    ptMaxJ = arFBm[j].ptRef() + arFBm[j].vecX() * arFBm[j].dLMax();
    //check if end-points of beams are close enough to each other. If so join beams
    if( abs(arBmJoined[arBmJoined.length() - 1].vecX().dotProduct(ptMaxI - ptMinJ)) <= U(100.5) ){
      nJoin = TRUE;
      ptMaxI = ptMaxJ;
    }
    else if( abs(arBmJoined[arBmJoined.length() - 1].vecX().dotProduct(ptMaxI - ptMaxJ)) <= U(100.5) ){
      nJoin = TRUE;
      ptMaxI = ptMinJ;
    }
    else if( abs(arBmJoined[arBmJoined.length() - 1].vecX().dotProduct(ptMinI - ptMinJ)) <= U(100.5) ){
      nJoin = TRUE;
      ptMinI = ptMaxJ;
    }
    else if( abs(arBmJoined[arBmJoined.length() - 1].vecX().dotProduct(ptMinI - ptMaxJ)) <= U(100.5) ){
      nJoin = TRUE;
      ptMinI = ptMinJ;
    }

    //Join beams   
    if(nJoin){
      //join beams.
      arBmJoined[arBmJoined.length() - 1].dbJoin(arFBm[j]);
      //loop over all beams again
      j = -1;
      nJoin = FALSE;
    }
  }
}

//Properties of TSL.
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
//Beam lstBeams[0];
Element lstElements[0];
//Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];
lstPropString.append(sType);
lstPropString.append(sMp);

//Loop over all joined beams and place anchors.
for(int i=0; i<arBmJoined.length(); i++){
  //Insertion pointof first anchor.
  Point3d ptSt = arBmJoined[i].ptRef() + arBmJoined[i].vecX() * (arBmJoined[i].dLMin() + dEdge);

  //Calculate the number of anchors to place.
  double dBmL = arBmJoined[i].dL();
  int nNrOfAnchors = int(dBmL - 2*dEdge)/dCentreSpacing + 1;
  double dBetweenAnchors = (dBmL - 2*dEdge)/nNrOfAnchors;

  //Place insertion points for anchors in an array.
  Point3d arPtAnchor[0];
  arPtAnchor.append(ptSt);
  for(int j=0; j<nNrOfAnchors; j++){
    arPtAnchor.append(arPtAnchor[arPtAnchor.length() -1] + arBmJoined[i].vecX() * dBetweenAnchors);
  }

  //Element which arBmJoined belongs to.
  Element elMp = arBmJoined[i].element();

  //Beam to place anchors on.
  Beam lstBeams[] = { arBmJoined[i] };
  
  //Add achors to the beams.
  for(int j=0; j<arPtAnchor.length();j++){
    Line ln(arPtAnchor[j],arBmJoined[i].vecY());
    Point3d ptGrip = ln.closestPointTo(arPtAnchor[j] + elMp.vecY() * U(300));
    Point3d lstPoints[0];
    lstPoints.append(arPtAnchor[j]);
    lstPoints.append(ptGrip);
    TslInst unFAnkers;
    unFAnkers.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints,
    lstPropInt, lstPropDouble,lstPropString ); // create new instance
  }
}






#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`8`!@``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$`#LH+#0L)3LT,#1"/SM&691@65%16;:"B6N4U[WBW]2]
MT,SN____[OS__\S0____________YO____________\!/T)"64Y9KF!@KO_U
MT/7_________________________________________________________
M___________$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`9,!:`,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`*=O`UPY5"H(&>:`)_[-EQG?%CUR?\*``:;,>CQ\>Y_PH`/[
M.E_YZ1?F?\*``:=*3@21'_@1_P`*`$_LZ3_GI%_WU_\`6H`7^S9>?GBX]S_A
M0!#<6SV^W>5.[.-IH`DM801YC8/H*RG+H8U)O9%JL3`CEDV_*O+']*TA!R9I
M3IN;(U7;[D]37?&*BK(].$%!619@AS\SCCL*Y:]>WNQ)G/HA9I=WRKT[GUKE
MC&VK(2(JLL*`"@`H`*`"@`H`*`"@`H`*`*\TN?E7IW/K7=0H6]Z1C.=]$0$Y
MJJE2^B(2$K(84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!3`4#`R:WC%05V3N
M(3FL92<G=C+>F#,[CUC/\Q68RR=YMQ#A!VW;Q2(Z6'!"'D=74-NXYX(IC&+&
M0@&5SY97[PZYI"L*%SL`CC0J02VX4`-1"K9*HPSGJM`6'>6=[,2K#>3L+=?>
M@+$6K'(A(]_Z4RRE#*8FR.G<5,H\Q,HJ2+;3AE`CY8_I6<*3D[&4*,I.PU5V
MCU)ZFNZ$5%6/1A!05D68(<_,XX["N6O7M[L29SZ(6:7=\J].Y]:Y8QMJR$B*
MK+"@`H`*`"@`H`*`"@`H`*`"@"O-+N^5>G<^M=U"A;WI&,YWT1`3FJJ5+Z(A
M(2LAA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%,!0,#)K>,5!79.XA.:QE)R
M=V,*D8^"9X'+1XR1CFI`G_M&X]5_*@`_M&X]5_*@`_M&X]5_*@`_M&X]5_*@
M`_M&X]5_*@`_M&X]5_*@"&>YDN-OF$?+TP*`(U4L<#K32OHAI-NR+<<808'7
MN:Z(QY3JC%119@AS\SCCL*Y*]>WNQ(G/HA9I=WRKT[GUKEC&VK(2(JLL*`"@
M`H`*`"@`H`*`"@`H`*`*\TN[Y5Z=SZUW4*%O>D8SG?1$!.:JI4OHB$A*R&%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4P%`P,FMXQ4%=D[B$YK&4G)W8PJ1B
MA34N0[#:!!0`4`%`!0`4`%`"JI8X'6FE?1#2;=D6XXP@P.O<UT1CRG5&*BBS
M!#GYG''85R5Z]O=B1.?1"S2[OE7IW/K7+&-M60D15984`%`!0`4`%`!0`4`%
M`!0`4`5YI<_*O3N?6NZA0M[TC&<[Z(@)S55*E]$0D)60PH`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"F`H&!DUO&*@KLG<,$UA.=WJ4D*%'>L^8=AW2D,*0$5
M62%`!0`4`%`!0`JJ6.!UII7T0TFW9%N.,(,#KW-=$8\IU1BHHLP0Y^9QQV%<
ME>O;W8D3GT0LTN[Y5Z=SZURQC;5D)$566%`!0`4`%`!0`4`%`!0`4`%`%>:7
M=\J].Y]:[J%"WO2,9SOHB`G-54J7T1"0E9#"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H``,T`."XJE44=MPL.Q6<IN6Y25@J`"@!-U.P7$S3$,IB"@`H`*`"@
M!54L<#K32OHAI-NR+<<808'7N:Z(QY3JC%119@AS\SCCL*Y*]>WNQ(G/HA9I
M=WRKT[GUKEC&VK(2(JLL*`"@`H`*`"@`H`*`"@`H`*`*\TN[Y5Z=SZUW4*%O
M>D8SG?1$!.:JI4OHB$A*R&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"A2:7,@L
M."@5+D.PM2,*`$R*=@$R:+"$I@%`!0`VF(*`"@`H`55+'`ZTTKZ(:3;LBW'&
M$&!U[FNB,>4ZHQ4468(<_,XX["N2O7M[L2)SZ(6:7=\J].Y]:Y8QMJR$B*K+
M"@`H`*`"@`H`*`"@`H`*`"@"O-+GY5Z=SZUW4*%O>D8SG?1$!.:JI4OHB$A*
MR&%`!0`4`%`!0`4`%`!0`4`%`!0``$T7L`X)ZU+D.PX`"IN,*0!G%,!-U%@N
M-IB"@`H`*`"@!55F.%!)]J`&4Q!0`4`*JEC@=::5]$-)MV1;CC"#`Z]S71&/
M*=48J*+,$.?F<<=A7)7KV]V)$Y]$+-+N^5>G<^M<L8VU9"1%5EA0`4`%`!0`
M4`%`!0`4`%`!0!7FEW?*O3N?6NZA0M[TC&<[Z(@)S55*E]$0D)60PH`*`"@`
MH`*`"@`H`*`"@`H`4*:ER'8<%`I-L=A:D`H`3=3L`F30(2F`4`%`!0`4`%`#
MD&74'ID4`7[_`/<K&L?R`YSCCTIB,R@`H`55+'`ZTTKZ(:3;LBW'&$&!U[FN
MB,>4ZHQ4468(<_,XX["N2O7M[L2)SZ(6:7=\J].Y]:Y8QMJR$B*K+"@`H`*`
M"@`H`*`"@`H`*`"@"O-+N^5>G<^M=U"A;WI&,YWT1`3FJJ5+Z(A(2LAA0`4`
M%`!0`4`%`!0`4``!-)M(+#@GK4N0[#L8I#"D`F13`3=18!*8@H`*`"@`H`*`
M"@`H`*`'1_ZQ?J*`+^J?\LOQ_I3$9E`"JI8X'6FE?1#2;=D6XXP@P.O<UT1C
MRG5&*BBS!#N^9NG8>M<U>OR^['<F<[:(6:7=\J].Y]:XXQMJS-(BJRPH`*`"
M@`H`*`"@`H`*`"@`H`KS2[OE7IW/K7=0H6]Z1C.=]$0$YJJE2^B(2$K(84`%
M`!0`4`%`!0`8S0`H3UJ7(=AP4"I;8["T@"@!-U.P7$S3$)0`4`%`!0`H!8X`
M)/H*`)1;OMRQ5!_M&@")EVMC(/N*`$H`*`"@`H`='_K%^HH`OZI_RR_'^E,1
MFJI8X'6FE?1#2;=D6XXP@P.O<UT1CRG5&*BBS!#N^9NG8>M<U>OR^['<F<[:
M(667/RKT[GUKCC'JS-+JR*K+"@`H`*`"@`H`*`"@`H`*`"@"O-+N^5>G<^M=
MU"A;WI&,YWT1`3FJJ5+Z(A(2LAA0`4`%`!0`4`*%)I-H+"A14N0[#JD84`)D
M4[`)DT6$)3`*`"@`H`*`"@`H`N:7_P`?#?[A_F*`&WW_`!]O^'\J8BO)][\!
M_*D,`P`QM!]SF@`W#CY1^M``6!)/EJ/;G_&@`W#`^1?UH`=&P\Q?D'4>M`%W
M5/\`EE^/]*8B".,(,#KW-=,8\IUQBHHLP0[OF;IV'K7-7K\ONQW)G.VB%EES
M\J].Y]:XXQZLS2ZLBJRPH`*`"@`H`*`"@`H`*`"@`H`KS2[OE7IW/K7=0H6]
MZ1C.=]$0$YJJE2^B(2$K(84`%`!0``$T7`<$]:ER'84`"IN,6D`9Q3`;NHL%
MQ*8@H`*`"@`H`*`"@`H`*`"@"YI?_'PW^X?YB@!M]_Q]O^'\J8BO)][\!_*D
M,;0`4`%`!0`Z/_6+]10!?U3_`)9?C_2F(=!#N^9NG8>M%>OR^['<Z9SMHA99
M<_*O3N?6N.,>K,TNK(JLL*`"@`H`*`"@`H`*`"@`H`*`*\TN[Y5Z=SZUW4*%
MO>D8SG?1$!.:JI4OHB$A*R&%`!0`H4TG)#L."@5/,QV%J0"@!-U.P"9-`A*8
M!0`4`%`!0!-%;22KN487U-``8X@"`[,V">!Q0!#0`4`%`!0`4`7-+_X^&_W#
M_,4`-OO^/M_P_E3$5Y/O?@/Y4AC:`"@`H`*`'1_ZQ?J*`+^J?\LOQ_I3$/EE
MS\J].Y]:XXQZLU2ZLBJRPH`*`"@`H`*`"@`H`*`"@`H`KS2[OE7IW/K7=0H6
M]Z1C.=]$0$YJJE2^B(2$K(8`$TFT@L.">M2Y#L.`Q2&%(!,BF`FZBP"4Q!0`
M4`%`!0`4`%`!0!J6/_'B?QIB,].I_P!T_P`J`(Z0QV]O[Q_.@`$C`Y&,_04`
M&XXQQ^0H`42,#G"_BHH`M:8Q-PPX^X>@]Q0`V\)6\<C';J,]J8B&21MQX3D#
M^`>E(8QF+8SCCT`%``&P,8'Y4`+YG(^1./:@!4=2WS"-0>Y!H`LP+9*PW2EV
MS_=(%,1)JG_++\?Z4`-KF.@*`"@`H`*`"@`H`*`"@`H`*`*\TN[Y5Z=SZUW4
M*%O>D8SG?1$!.>!55*E]%L0D`4]ZP<BK#@H%2VQV%I`%`";J=@N)FF(2@`H`
M*`"@`H`*`"@`H`*`"@#4L?\`CQ/XTQ&>G4_[I_E0!'2&%`!0`4`%`%S2_P#C
MX;_</\Q0`V^_X^W_``_E3$5Y/O?@/Y4AB8/I0`,,*#ZT`,S3$%`#H_\`6)]1
M0!HZI_RR_'^E`#:YCH"@`H`*`"@`H`*`"@`H`*`()I<_*O3N:[*%&WOR,9SZ
M(00$ID]?2E5Q%W:.PU3TU(\8XQBLA!0`F13L`F30(2F`4`%`!0`4`%`%MK18
M8EDE;<#C`6@1#)L*DJ@7!'<F@9&`2<`9-`"['SC:WY4`'EOC.QL9QG%`!L?.
M-K?E0`;&P3M/'M0!IV0(LB""#SUIB,^-22<`G@]/I0!'@XS@X/>D,2@`H`*`
M"@"YI?\`Q\-_N'^8H`;??\?;_A_*F(B3F[C!&02H(_*@"UJ0`>,`8&*`*4GW
M%^I_I0!'0`4`.C_UB?44`:.J?\LOQ_I0`VN8Z`H`*`"@`H`*`"@`H`*`()I<
M_*O3N:[*%#[4C*<^B%ABQAFZ]A4UZW-[L=APA;5DU<IH0W(`4-WSBKAV(F5J
MU,PH`*`"@`H`*`"@`H`*`-.^_P"/./ZC^1IB,\_ZL_4?UI`,H&%`!0`4`+N.
M,9..M`&G8_\`'B?QIB*$;,,@$C@]_:@!F]O[S<>](8A))R>30`[S9`<AVR.^
M:`#SI`2?,?)Z_,>:`%CDC_Y:^8P]`>*8C0LKB*1S'%%LP,YH`JWW_'V_X?RH
M`BC_`./R+_>7^E`%K4_]8GTH`I2?<7ZG^E`$=`!0`Z/_`%B?44`:.J?\LOQ_
MI0`VN8Z`H`*`"@`H`*`"@`H`@FES\J].YKLH4/M2,ISZ(6&+^)A]!2KU[^['
M8(0ZLFKD-0H`AN?]6/K5PW(GL5JU,PH`*`"@`H`*`"@`H`*`-.^_X\X_J/Y&
MF(SS_JS]1_6D`R@84`%`!0`4`:EC_P`>)_&F(STZG_=/\J`&HC.V$4L?:D,"
MA5BK<$'!H`:XVNRCH#BF(;0`4`7=*_X^6_W#_,4`)??\?;_A_*@"*/\`X_(O
M]Y?Z4`6M3_UB?2@"E)]Q?J?Z4`1T`%`#H_\`6)]10!HZI_RR_'^E`#:YCH"@
M`H`*`"@`H`*`()I<_*O3N:[*%#[4C*<^B%ABZ,WX"E7KW]V(0AU9-7(:A0`4
M`0W/^K'UJX;D3V*U:F9+;1":=8V)`/I]*`)[C%M)LC4=/O'DTQ%:4Y?)ZD#^
M5(8BKN!.Y1CU-`!L/JOYB@`*$'&5/_`A0`;#@G*\?[0H`4QL#@E?P8&@#0O_
M`/CSC^H_D:8BD8SY1.5Y(_B'O0!'L/JOYBD,0`D\?SH`<(G.<#./>@!/+?`.
MTX/3B@!""IP01]:`-2S4K9$,"#SU%,1G+U/^Z?Y4`6=)_P!;)_NT`07'_'Q)
M_OG^=`$,O^M?_>-`#:`"@"[I7_'RW^X?YB@!+[_C[?\`#^5`$4?_`!^1?[R_
MTH`M:G_K$^E`%*3[B_4_TH`CH`*`'1_ZQ/J*`-'5/^67X_TH`;7,=`4`%`!0
M`4`%`$$TN?E7IW-=E"A]J1E.?1%<GTK6I4OHC-(O+]T?2O/>YT(6D,*`"@"&
MY_U8^M7#<B>Q6K4S+%A_Q^1_C_(T`2:A_P`?)^@IB*TGW_P'\J0QE`!0`4`%
M`!0!IWW_`!YQ_4?R-,1GG_5GZC^M(!E`PH`*`$S3L*Y/%=F'[D46?4@D_P`Z
M=@-*WF:>T9W`!Y'%(#+7O_NG^5`%G2?]9)]*`(+C_CXD_P!\_P`Z`(9?]:_^
M\:`&T`%`%W2O^/EO]P_S%`"7W_'V_P"'\J`(H_\`C\B_WE_I0!:U/_6)]*`*
M4GW%^I_I0!'0`4`.C_UB?44`:.J?\LOQ_I0`VN8Z`H`*`"@`H`@FES\J].YK
MLH4/M2,ISZ(KD^E:U*E]$9I"5B,OK]T?2N5[FZ%I#"@`H`AN?]6/K5PW(GL5
MJU,RQ8?\?D?X_P`C0!)J'_'R?H*8BM)]_P#`?RI#&4`%`!0`4`%`&G??\><?
MU'\C3$9Y_P!6?J/ZT`/2VD:$R\!`,YSUI6&,51S]#_*FA$=4`4`%`&K8?\>!
M_&I8&>O?_=/\J`+.D_ZR3Z4`07'_`!\2?[Y_G0!#+_K7_P!XT`-H`*`+NE?\
M?+?[A_F*`$OO^/M_P_E0!%'_`,?D7^\O]*`+6I_ZQ/I0!2D^XOU/]*`(Z`"@
M!T?^L3ZB@#1U3_EE^/\`2@!M<QT!0`4`%`$$TN?E7IW-=E"A]J1E.?1%<GTK
M6I4OHC-(2L1A0!?7[H^E<KW-T+2&%`!0!#<_ZL?6KAN1/8K5J9EBP_X_(_Q_
MD:`)-0_X^3]!3$5I/O\`X#^5(8R@`H`*`"@"6*WEE^XA(]>@H`OZ@-MJ@/9@
M/T-,1G-_JS]1_6F@+\7_`""?P/\`.A@45[_0_P`J2`BJ@"@!*38&K8?\>!_&
MD!07O_NG^5`%G2?]9)]*`(+C_CXD_P!\_P`Z`(9?]:_^\:`&T`%`%W2O^/EO
M]P_S%`"7W_'V_P"'\J`(H_\`C\B_WE_I0!:U/_6)]*`*4GW%^I_I0!'0`4`.
MC_UB?44`:.J?\LOQ_I0`VN8Z`H`*`()I<_*O3N:[*%#[4C*<^B*Y/I6M2I?1
M&:0E8C"@`H`OK]T?2N5[FZ%I#"@`H`AN?]6/K5PW(GL5JU,RQ8?\?D?X_P`C
M0!)J'_'R?H*8BM)]_P#`?RI#&4`%`!FG8+@K%3D=::0B874X',K5NH1BKR%<
MNWYS:1D]R/Y&N=C,]O\`5GZC^M-`7XO^03^!_G0P**]_H?Y4D!%5`)2;`*0&
MK8?\>!_&@"@O?_=/\J`+.D_ZR3Z4`07'_'Q)_OG^=`$,O^M?_>-`#:`"@"[I
M7_'RW^X?YB@!+[_C[?\`#^5`$4?_`!^1?[R_TH`M:G_K$^E`%*3[B_4_TH`C
MH`*`'1_ZQ/J*`-'5/^67X_TH`;7,=`4`032Y^5>G<UV4*'VI&4Y]$5R?2M:E
M2^B,TA*Q&%`!0`4`7U^Z/I7*]S="TAA0`4`0W/\`JQ]:N&Y$]BM6IF6+#_C\
MC_'^1H`DU#_CY/T%,16<9D`[D`?I189/<V@MXU);<2?PH$5W_P!6OU/]*:`9
M3`4#')KHC%07-(D0G-8RDY.[&:E]_P`><?U'\JS&9[?ZL_4?UIH"_%_R"?P/
M\Z&!17O]#_*D@(:;`*0!0!JV'_'@?QH`H+W_`-T_RH`LZ3_K)/I0!!<?\?$G
M^^?YT`0R_P"M?_>-`#:`"@"[I7_'RW^X?YB@!+[_`(^W_#^5`$4?_'Y%_O+_
M`$H`M:G_`*Q/I0!2D^XOU/\`2@".@`H`='_K$^HH`T=4_P"67X_TH`;7,=!!
M-+GY5Z=S790H?:D93GT17)]*UJ5+Z(S2$K$84`%`!0`4`7U^Z/I7*]S="TAA
M0`4`0W/^K'UJX;D3V(8XGD.$4L?:M3,OV=D\4JR.P!&?E%`B'4/^/D_04P*Q
M_P"/A/\`@/\`(52`T-3_`-6GUJ0,Y_\`5K]3_2F@&@8Y-=,8J"YI$B$YK&4G
M)W8PJ1FI??\`'G']1_*I`SV_U9^H_K30%^+_`)!/X'^=#`HKW^A_E2`AH`*`
M"@#5L/\`CP/XT`4%[_[I_E0!9TG_`%DGTH`@N/\`CXD_WS_.@"&7_6O_`+QH
M`;0`4`7=*_X^6_W#_,4`)??\?;_A_*@"*/\`X_(O]Y?Z4`6M3_UB?2@"E)]Q
M?J?Z4`1T`%`#H_\`6)]10!HZI_RR_'^E`%::7/RKT[FKH4/M2+G/HBN3Z5K4
MJ7T1FD)6(PH`*`"@`H`*`'B>0#&[]*GDB5S,M:>QFG99#N`7/ZBDX1#G8EVQ
MCN'1#A1C`_"ER(.9D,DT@;`;L.WM3Y(ASLC:5W&&.1]*:@EL)R;$#L!@,P'U
MJA%BP=C>1@L2.>_L:&!)J'_'R?H*D"L?^/A/^`_R%4@-#4_]6GUJ0*#<1J?<
M_P!*VI-*[8F1$YJ92<G=@%2,*`-2^_X\X_J/Y5(&>W^K/U']::`OQ?\`()_`
M_P`Z&!1'?Z'^5("&@`H`*`-6P_X\#^-`%!>_^Z?Y4`6=)_UDGTH`@N/^/B3_
M`'S_`#H`AE_UK_[QH`;0`4`7=*_X^6_W#_,4`)??\?;_`(?RH`BC_P"/R+_>
M7^E`%O4_]8GTH`J-#(R+A3U/]*`&_9Y?[GZT`(8)0,E#^'-`"QQ2>8OR-U':
M@"]JG_++\?Z4`9Q/I714J7T0DA*Q&%`!0`4`%`!0`4`%`%S2O^/EO]P_S%)@
M)??\?;_A_*D!6E^_^`_E5(!M`!0!8T__`(_(_P`?Y&A@2ZA_Q\GZ"I`K'_CX
M3_@/\A5(#0U/_5I]:D#.D_U:_4_TIH!E,`H`*`-2^_X\X_J/Y5(&>W^K/U']
M::`OQ?\`()_`_P`Z0%$=_H?Y4`0T`%`!0!JV'_'@?QH`H+W_`-T_RH`LZ3_K
M)/I0!!<?\?$G^^?YT`0R_P"M?_>-`#:`"@"[I7_'RW^X?YB@!+[_`(^W_#^5
M`$*L$NHV8X`*D_I0!I&]M2<EP?\`@)_PH`/M=G_>7_O@_P"%`"BYM&'WD_+%
M`!Y]I_?2@`\^T_OI0`//:2$%W0D=/:@#'J@"@`H`*`"@`H`*`"@`H`N:5_Q\
MM_N'^8I,!+[_`(^W_#^5("M+]_\``?RJD`V@`H`L:?\`\?D?X_R-#`EU#_CY
M/T%2!!TG4_[O\A6\$E'F8B]J?^K3ZU@,SI/]6OU/]*:`93`*`"@#4OO^/./Z
MC^52!G-_JS]1_6@#0B_Y!/X'^=`%$=_H?Y4`0T`%`!0!JV'_`!X'\:`*"]_]
MT_RH`LZ3_K)/I0!!<?\`'Q)_OG^=`$,O^M?_`'C0`V@`H`NZ5_Q\M_N'^8H`
M2^_X^W_#^5`%:7[_`.`_E0`R@`H`*`"@`H`*`%J@"@`H`*`"@`H`*`"@`H`N
M:5_Q\M_N'^8I,!+[_C[?\/Y4@*TOW_P'\JI`-H`*`+&G_P#'Y'^/\C0P)=0_
MX^3]!4@5S_KT_P"`_P`A57T`OZG_`*M/K4@9TG^K7ZG^E-`,I@)2N`47`U;[
M_CSC^H_E2`SF_P!6?J/ZT`:$7_()_`_SH`HCO]#_`"H`AH`*`"@#5L/^/`_C
M0!07O_NG^5`%G2?]9)]*`(Y8G>>3`XWGD_6@!'M'9V8.F"<]_P#"@!OV-_[Z
M?K_A0`AM)`>"I^AH`M:="\<[,V/NX_44`,O$9[M]H)Z?R%`$3VKLV05Z#O[4
M`-^R2>J_G0`AM9`.,'Z&@!/LTO\`<_44`+]EF_NC_OH4`'V6;^Z/^^A0`?99
MO[H_[Z%`$54`4`%`!0`4`%`!0`4`%`%S2O\`CY;_`'#_`#%)@)??\?;_`(?R
MI`5I?O\`X#^54@&T`%`%G3QB[C_'^1K64.6%WN(DU#_CY/T%8#*Q_P"/A/\`
M@/\`(52`T-3_`-6GUJ0,Z3_5K]3_`$H`CH`*`"@#5OO^/./ZC^5`&<W^K/U'
M]:`-"+_D$_@?YT`41W^A_E0!#0`4`%`&K8?\>!_&@"@O?_=/\J`'6=R+9V)4
MMD8XH`M_VHG_`#S;\Z`#^U$_YYM^=``-3B)^:-OT-`"_VE;_`//-_P`A_C0`
MHU*`=$?\A_C0`?VE`?X'_(?XT`)_:5O_`,\W_(?XT`*-0MFZJP^JB@!?MUKZ
M?^.T`'VZU]/_`!V@`^W6OI_X[0`?;K7T_P#':``7EHW7C_@-`&55`%`!0`4`
M%`!0`4`%`!0!<TK_`(^6_P!P_P`Q28"7W_'V_P"'\J0%:7[_`.`_E5(!M`"@
M8Y-=$8J"YI$D]@<WL?X_R-8SDY:L9+J'_'R?H*S&5C_Q\)_P'^0H`T-3_P!6
MGUH`SI/]6OU/]*`(Z`"@`H`U;[_CSC^H_E0!G-_JS]1_6@#0B_Y!/X'^=`%$
M=_H?Y4`0T`%`!0!JV'_'@?QH`H+W_P!T_P`J`(:`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@!:H`H`*`"@`H`*`"@`H`*`+FE?\?+?[A_F*3`2^_X^W_#^5("M
M+]_\!_*J`:#@TXSY7<0$YHE-R=QD^G_\?L?X_P`C4`3:A_Q\GZ"@"L?^/A/^
M`_R%`&AJ?^K3ZT`9TG^K7ZG^E`$=`!0`4`:M]_QYQ_4?RH`SF_U9^H_K0!HV
MZE]+"J,D@X'XT`0I9/\`Q`],8%`!_9_^_0`GV#VD_*@!O]GMZM_WS0!>MHC%
M:E.2>>V*`*4=I)SN!7((Z9H`/[//]YO^^/\`Z]`"&PQU=O\`OC_Z]`#38MGA
MLCW%`!]A?NWZ4`'V%O[W_CM`!]A;^]_X[0`?8B.K_I0`TV;YX92/>@`^QO\`
MWD_7_"@`^QO_`'T_7_"@`^QO_?3]?\*`#[&_]]/U_P`*`$-I(#_"?<&@`%I)
M_LC\:`(:H`H`*`"@`H`*`"@`H`*`+FE?\?+?[A_F*3`2^_X^W_#^5("M+]_\
M!_*@!E`!0!8T_P#X_8_Q_D:`)M0_X^3]!0!6/_'PG_`?Y"@#0U/_`%:?6@#.
MD_U:_4_TH`CH`*`"@#5OO^/./ZC^5`&<W^K/U']:`)H;^6&(1JJ$#U!H`?\`
MVG-_=C_(_P"-`!_:<W]V/\C_`(T`*-4DQS&N?:@!?[4?_GFOYT`']J/_`,\U
M_.@`_M1_^>:_G0`?VH__`#S7\Z`%&JG',//LU`"_VK_TQ_\`'O\`ZU`!_:O_
M`$Q_\>_^M0`?VK_TQ_\`'O\`ZU`!_:O_`$Q_\>_^M0`X:HN.8B#[&@`_M1/^
M>;?G0`?VHG_/-OSH`/[43_GFWYT`']J)_P`\V_.@!1J4!^]&^?H*`#^TK?\`
MYYO^0_QH`9/?PR1,J*ZL>^!_C0!GU0!0`4`%`!0`4`%`"47`*5P+NE?\?+?[
MA_F*0"7W_'V_X?RH`K2_?_`?RH`90`4`6-/_`./V/\?Y&@";4/\`CY/T%`%8
M_P#'PG_`?Y"@#0U/_5I]:`,Z3_5K]3_2@".@`H`*`-6^_P"/./ZC^5`&<W^K
M/U']:`(Z`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`6J`*
M`"@`H`2@`I7`*0!0`4`7=*_X^6_W#_,4`)??\?;_`(?RH`K2_?\`P'\J`&4`
M%`%C3_\`C]C_`!_D:`)M0_X^3]!0!6/_`!\)_P`!_D*`-:ZMS<*H#`8.:`(?
ML"[0"%./4F@`_L]/[B_]]&@!#8*1_JP/<,:`&_V</3]:`+%S`TL"HN!@CK]*
M`(!8?+M(SSZT`']GK_=_6@!/L`_YY_\`CU`#?[-_WOS%``-.'</_`-]"@!?[
M.'H__?0H`/[.'H__`'T*`$_L]?[LGYC_``H`;_9Q_P!K\J`%_L__`'Z`#^S_
M`/?H`/[/_P!^@!/L'M)^5`#?[/?U;_OF@!KV:QCYY2OU7_Z]`$$B*N"K%@?4
M8H`90`4`%`!0`4`%`"U0!0`E*X!1<`I`%`!0`4`%`%W2O^/EO]P_S%`"7W_'
MV_X?RH`K2_?_``'\J`&4`%`%C3_^/V/\?Y&@";4/^/D_04`5)3B3(Z@#^5`#
M_M=Q_P`]6H`/M=Q_SU:@!1>W"])3^(!H`7[?<_\`/3_QT4`'V^Y_YZ?^.B@`
M^WW/_/3_`,=%`!]ON?\`GI_XZ*`%&H7`/+@_510`[^T;CU7\J`#^T;CU7\J`
M#^T;CU7\J`#^T;CU7\J``:E.#_"?8B@!W]IS?W8_R/\`C0`?VG-_=C_(_P"-
M`!_:<W]V/\C_`(T`']IS?W8_R/\`C0`#4YL\I'^1_P`:`'?VH_\`SS7\Z`#^
MU'_YYK^=`$%Q=M.02B@C\:`(&8MU-`"4`%`!0`4`%`!0`4[@%(`H`*`"@`H`
M*`"@`H`NZ5_Q\M_N'^8H`2^_X^W_``_E0!6E^_\`@/Y4`,H`*`+&G_\`'['^
M/\C0!-J'_'R?H*`*DOW_`,!_*@!E`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%W2O^/E
MO]P_S%`%Y[2.24R-DDT`'V9?7]*``VP[-^E`#39JW7!^JT`.BM4B<,`N1Z+0
M`DUHLLN]B?3%`"?9$/4(?^`"@`^QIZ)_WP*`$-DI&"J?@N*`&_8$]%H`7["G
MHGY4`'V%/1/RH`/L*]E3\J`&FP4CE4_#B@!/[/3^ZOYF@!?[/3^XO_?1H`/[
M/3^XO_?1H`#8)_SS7_OHT`-.GJ1P@'T8T`)_9P]/UH`KR)"CE`A9@<=:`*\@
M`D8#H":`&T`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`.#L!@,0/8T`'F/_?;\Z`#S'_OM^=`!YC_`-]OSH`/,?\`OM^=`#A/
M*HP)7`]F-`!]HF_Y[2?]]&@`^T3?\]I/^^C0`?:)O^>TG_?1H`/M$W_/:3_O
MHT`*+J<=)7_$YH`7[7<?\]6H`/M=Q_SU:@`^UW'_`#U:@`^UW'_/5J`%%[<+
MTE/X@&@!?M]S_P`]/_'10`?;[G_GI_XZ*`(GE=R2S'GKCC-`#*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
3`H`*`"@`H`*`"@`H`*`"@#__V0``
`







#End
