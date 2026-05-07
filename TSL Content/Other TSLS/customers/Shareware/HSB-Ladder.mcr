#Version 7
#BeginDescription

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
Unit (1,"inch");

//Number of blocks
int arNNrOfBlocks[] = {1,5};
PropInt nNrOfBlocks(0,arNNrOfBlocks,"Nr of blocks",1);

//Specify heights
PropDouble dHeight1(0, U(24.25), "Height: A");
PropDouble dHeight2(1, U(44.50), "Height: B");
PropDouble dHeight3(2, U(66.00), "Height: C");

//Determine which side the blocking should be placed.
String arSSide[0];
int arNSide[0];
arSSide.append("Outside");arNSide.append(1);
arSSide.append("Inside");arNSide.append(-1);
PropString sSide(0,arSSide,"Side",1);
int nSide = arNSide[arSSide.find(sSide,1)];


//This is the insert routine
//that takes care of the selection of an element
if(_bOnInsert){
  _Beam.append(getBeam("Select first stud"));
  _Beam.append(getBeam("Select second stud"));

  showDialog();

  return;
}

if(_Beam.length() < 2){eraseInstance(); return;}

for(int i=0;i<_Beam.length();i++){
  Beam bm = _Beam[i];
  if(	 	bm.type()== _kStud || 
			bm.type()== _kSFStudLeft || 
			bm.type()== _kSFStudRight ){
    //Do nothing. Beamtypes are OK.
  }
  else{
    reportNotice("Wrong beamtype selected. Select studs.\nInsert tsl again.");
    eraseInstance();
    return;
  }
}

if( _Map.hasEntity("bmBlTop") ){
  Entity ent = _Map.getEntity("bmBlTop");
  ent.dbErase();
}
if( _Map.hasEntity("bmBlBot") ){
  Entity ent = _Map.getEntity("bmBlBot");
  ent.dbErase();
}
if( _Map.hasEntity("bmBlLow") ){
  Entity ent = _Map.getEntity("bmBlLow");
  ent.dbErase();
}

if( _Map.hasEntity("bmBlMid") ){
  Entity ent = _Map.getEntity("bmBlMid");
  ent.dbErase();
}

if( _Map.hasEntity("bmBlHigh") ){
  Entity ent = _Map.getEntity("bmBlHigh");
  ent.dbErase();
}

_Map = Map();

Beam bmF = _Beam[0];
Beam bmT = _Beam[1];

Element el = bmF.element();
if( !el.bIsValid() )return;

_Pt0 = el.ptOrg();

CoordSys csEl = el.coordSys();
Vector3d vX = csEl.vecX();
Vector3d vY = csEl.vecY();
Vector3d vZ = csEl.vecZ();
csEl.vis(1);

//Make sure that bmF is closest to the origin of the element.
if(vX.dotProduct(bmT.ptCen() - bmF.ptCen())<0){
  Beam bmTmp = bmF;
  bmF = bmT;
  bmT = bmTmp;
}

//Find insertion point.
//Calculate 
Point3d ptMax = bmF.ptRef() + bmF.vecX() * bmF.dLMax();
Point3d ptMin = bmF.ptRef() + bmF.vecX() * bmF.dLMin();
double  dBetweenStuds = vX.dotProduct(bmT.ptCen() - bmF.ptCen());
if(vY.dotProduct(bmF.vecX())<0){
  Point3d ptTmp = ptMin;
  ptMin = ptMax;
  ptMax = ptTmp;
}
Point3d ptTopBl = ptMax + vX * 0.5 * bmF.dD(vX) + vZ * 0.5 * bmF.dD(vZ) * nSide;


//Beam which will be created.
Beam bmBlTop;

double dBmL = U(1);
double dBmW = U(1.5);
double dBmH = U(5.5);

bmBlTop.dbCreate(ptTopBl, vX, vY, vZ, dBmL, dBmH, dBmW, 0, -1, -nSide);
bmBlTop.setType(_kBlocking);
_Map.setEntity("bmBlTop", bmBlTop);
bmBlTop.setColor(1);
bmBlTop.stretchDynamicTo(bmF);
bmBlTop.stretchDynamicTo(bmT);

if(nNrOfBlocks == arNNrOfBlocks[1]){// 5
  dBmW = U(1.5);
  dBmH = U(3.5);

  Point3d ptBotBl = ptMin + vX * 0.5 * bmF.dD(vX) + vZ * 0.5 * bmF.dD(vZ) * nSide;
  Point3d ptLowBl = ptBotBl + vY * dHeight1;
  Point3d ptMidBl = ptBotBl + vY * dHeight2;
  Point3d ptHighBl = ptBotBl + vY * dHeight3;


  Beam bmBlBot;
  Beam bmBlLow;
  Beam bmBlMid;
  Beam bmBlHigh;
  bmBlBot.dbCreate(ptBotBl, vX, vY, vZ, dBmL, dBmH, dBmW, 0, 1, -nSide);
  bmBlBot.setType(_kBlocking);
  _Map.setEntity("bmBlBot", bmBlBot);
  bmBlBot.setColor(1);
  bmBlBot.stretchDynamicTo(bmF);
  bmBlBot.stretchDynamicTo(bmT);

  bmBlLow.dbCreate(ptLowBl, vX, vY, vZ, dBmL, dBmH, dBmW, 0, 1, -nSide);
  bmBlLow.setType(_kBlocking);
  _Map.setEntity("bmBlLow", bmBlLow);
  bmBlLow.setColor(1);
  bmBlLow.stretchDynamicTo(bmF);
  bmBlLow.stretchDynamicTo(bmT);


  bmBlMid.dbCreate(ptMidBl, vX, vY, vZ, dBmL, dBmH, dBmW, 0, 1, -nSide);
  bmBlMid.setType(_kBlocking);
  _Map.setEntity("bmBlMid", bmBlMid);
  bmBlMid.setColor(1);
  bmBlMid.stretchDynamicTo(bmF);
  bmBlMid.stretchDynamicTo(bmT);


  bmBlHigh.dbCreate(ptHighBl, vX, vY, vZ, dBmL, dBmH, dBmW, 0, 1, -nSide);
  bmBlHigh.setType(_kBlocking);
  _Map.setEntity("bmBlHigh", bmBlHigh);
  bmBlHigh.setColor(1);
  bmBlHigh.stretchDynamicTo(bmF);
  bmBlHigh.stretchDynamicTo(bmT);  
}



#End
#BeginThumbnail
M_]C_X``02D9)1@`!`@$`&0`9``#_X0U>17AI9@``34T`*@````@`!P$2``,`
M```!``$```$:``4````!````8@$;``4````!````:@$H``,````!``,```$Q
M``(````4````<@$R``(````4````AH=I``0````!````G````,@````)````
M`0````D````!061O8F4@4&AO=&]S:&]P(#<N,``R,#`T.C$R.C$W(#$U.C4T
M.C0R``````.@`0`#`````?__``"@`@`$`````0```9"@`P`$`````0```2P`
M````````!@$#``,````!``8```$:``4````!```!%@$;``4````!```!'@$H
M``,````!``(```(!``0````!```!)@("``0````!```,,`````````!(````
M`0```$@````!_]C_X``02D9)1@`!`@$`2`!(``#_[0`,061O8F5?0TT``O_N
M``Y!9&]B90!D@`````'_VP"$``P("`@)"`P)"0P1"PH+$14/#`P/%1@3$Q43
M$Q@1#`P,#`P,$0P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P!#0L+#0X-
M$`X.$!0.#@X4%`X.#@X4$0P,#`P,$1$,#`P,#`P1#`P,#`P,#`P,#`P,#`P,
M#`P,#`P,#`P,#`P,#/_``!$(`&``@`,!(@`"$0$#$0'_W0`$``C_Q`$_```!
M!0$!`0$!`0`````````#``$"!`4&!P@)"@L!``$%`0$!`0$!``````````$`
M`@,$!08'"`D*"Q```00!`P($`@4'!@@%`PPS`0`"$0,$(1(Q!4%181,B<8$R
M!A21H;%"(R054L%B,S1R@M%#!R624_#A\6-S-1:BLH,F1)-49$7"HW0V%])5
MXF7RLX3#TW7C\T8GE*2%M)7$U.3TI;7%U>7U5F9VAI:FML;6YO8W1U=G=X>7
MI[?'U^?W$0`"`@$"!`0#!`4&!P<&!34!``(1`R$Q$@1!46%Q(A,%,H&1%*&Q
M0B/!4M'P,R1BX7*"DD-3%6-S-/$E!A:BLH,')C7"TD235*,79$55-G1EXO*S
MA,/3=>/S1I2DA;25Q-3D]*6UQ=7E]59F=H:6IK;&UN;V)S='5V=WAY>GM\?_
MV@`,`P$``A$#$0`_`/54DDDE,7AY8X,(:\@[2=0#V6.T=>.4[$.;3ZC:VVEP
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
M24T$"@```````0``.$))32<0```````*``$``````````CA"24T#]0``````
M2``O9F8``0!L9F8`!@```````0`O9F8``0"AF9H`!@```````0`R`````0!:
M````!@```````0`U`````0`M````!@```````3A"24T#^```````<```____
M_________________________P/H`````/__________________________
M__\#Z`````#_____________________________`^@`````____________
M_________________P/H```X0DE-!`@``````!`````!```"0````D``````
M.$))300>```````$`````#A"24T$&@`````#40````8``````````````2P`
M``&0````#@!"`&P`;P!C`&L`:0!N`&<`+0!-`&\`9`!E`&P````!````````
M``````````````````$``````````````9````$L````````````````````
M``$`````````````````````````$`````$```````!N=6QL`````@````9B
M;W5N9'-/8FIC`````0```````%)C=#$````$`````%1O<"!L;VYG````````
M``!,969T;&]N9P``````````0G1O;6QO;F<```$L`````%)G:'1L;VYG```!
MD`````9S;&EC97-6;$QS`````4]B:F,````!```````%<VQI8V4````2````
M!W-L:6-E241L;VYG``````````=G<F]U<$E$;&]N9P`````````&;W)I9VEN
M96YU;0````Q%4VQI8V5/<FEG:6X````-875T;T=E;F5R871E9`````!4>7!E
M96YU;0````I%4VQI8V54>7!E`````$EM9R`````&8F]U;F1S3V)J8P````$`
M``````!28W0Q````!`````!4;W`@;&]N9P``````````3&5F=&QO;F<`````
M`````$)T;VUL;VYG```!+`````!29VAT;&]N9P```9`````#=7)L5$585```
M``$```````!N=6QL5$585`````$```````!-<V=E5$585`````$```````9A
M;'1486=415A4`````0``````#F-E;&Q497AT27-(5$U,8F]O;`$````(8V5L
M;%1E>'1415A4`````0``````"6AO<GI!;&EG;F5N=6T````/15-L:6-E2&]R
M>D%L:6=N````!V1E9F%U;'0````)=F5R=$%L:6=N96YU;0````]%4VQI8V56
M97)T06QI9VX````'9&5F875L=`````MB9T-O;&]R5'EP965N=6T````115-L
M:6-E0D=#;VQO<E1Y<&4`````3F]N90````ET;W!/=71S971L;VYG````````
M``IL969T3W5T<V5T;&]N9P`````````,8F]T=&]M3W5T<V5T;&]N9P``````
M```+<FEG:'1/=71S971L;VYG```````X0DE-!!$```````$!`#A"24T$%```
M````!`````4X0DE-!`P`````#$P````!````@````&````&```"0````##``
M&``!_]C_X``02D9)1@`!`@$`2`!(``#_[0`,061O8F5?0TT``O_N``Y!9&]B
M90!D@`````'_VP"$``P("`@)"`P)"0P1"PH+$14/#`P/%1@3$Q43$Q@1#`P,
M#`P,$0P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P!#0L+#0X-$`X.$!0.
M#@X4%`X.#@X4$0P,#`P,$1$,#`P,#`P1#`P,#`P,#`P,#`P,#`P,#`P,#`P,
M#`P,#`P,#/_``!$(`&``@`,!(@`"$0$#$0'_W0`$``C_Q`$_```!!0$!`0$!
M`0`````````#``$"!`4&!P@)"@L!``$%`0$!`0$!``````````$``@,$!08'
M"`D*"Q```00!`P($`@4'!@@%`PPS`0`"$0,$(1(Q!4%181,B<8$R!A21H;%"
M(R054L%B,S1R@M%#!R624_#A\6-S-1:BLH,F1)-49$7"HW0V%])5XF7RLX3#
MTW7C\T8GE*2%M)7$U.3TI;7%U>7U5F9VAI:FML;6YO8W1U=G=X>7I[?'U^?W
M$0`"`@$"!`0#!`4&!P<&!34!``(1`R$Q$@1!46%Q(A,%,H&1%*&Q0B/!4M'P
M,R1BX7*"DD-3%6-S-/$E!A:BLH,')C7"TD235*,79$55-G1EXO*SA,/3=>/S
M1I2DA;25Q-3D]*6UQ=7E]59F=H:6IK;&UN;V)S='5V=WAY>GM\?_V@`,`P$`
M`A$#$0`_`/54DDDE,7AY8X,(:\@[2=0#V6.T=>.4[$.;3ZC:VVEPH,$.<YD?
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
M96=I;CTG[[N_)R!I9#TG5S5-,$UP0V5H:4AZ<F53>DY48WIK8SED)S\^"CP_
M861O8F4M>&%P+69I;'1E<G,@97-C/2)#4B(_/@H\>#IX87!M971A('AM;&YS
M.G@])V%D;V)E.FYS.FUE=&$O)R!X.GAA<'1K/2=835`@=&]O;&MI="`R+C@N
M,BTS,RP@9G)A;65W;W)K(#$N-2<^"CQR9&8Z4D1&('AM;&YS.G)D9CTG:'1T
M<#HO+W=W=RYW,RYO<F<O,3DY.2\P,B\R,BUR9&8M<WEN=&%X+6YS(R<@>&UL
M;G,Z:5@])VAT='`Z+R]N<RYA9&]B92YC;VTO:5@O,2XP+R<^"@H@/')D9CI$
M97-C<FEP=&EO;B!A8F]U=#TG=75I9#HR9C,V.3!E-RTU,#9D+3$Q9#DM838U
M,2UB.3DT9#EF934P,C`G"B`@>&UL;G,Z>&%P34T])VAT='`Z+R]N<RYA9&]B
M92YC;VTO>&%P+S$N,"]M;2\G/@H@(#QX87!-33I$;V-U;65N=$E$/F%D;V)E
M.F1O8VED.G!H;W1O<VAO<#HX,F9C9F)F-RTU,#9C+3$Q9#DM838U,2UB.3DT
M9#EF934P,C`\+WAA<$U-.D1O8W5M96YT240^"B`\+W)D9CI$97-C<FEP=&EO
M;CX*"CPO<F1F.E)$1CX*/"]X.GAA<&UE=&$^"B`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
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
AP^%T5*-B.=Q55=&1550%55`554!550%55`554!550/_9
`
#End
