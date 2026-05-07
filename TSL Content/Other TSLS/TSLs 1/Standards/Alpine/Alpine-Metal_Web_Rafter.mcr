#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
28.02.2011  -  version 1.3





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
// basics and props
U(1,"mm");

PropDouble dBmHeight(0,U(47),T("|Beams Height|"));
//PropDouble dBase(1,U(10),T("|Base Offset|"));

//PropDouble dOff(2,U(10),T("Top MP Offset|"));
//PropDouble dOff(3,U(10),T("|Bottom MP Offset|"));

PropDouble dThick(1,U(1),T("|Plate Thickness|"));

String strDetailUp[]={T("|Detail B|"),T("|Detail D|")};
PropString pRafterDetailTop(0, strDetailUp,T("|Rafter Detail Top|"));
int nDetailTop=strDetailUp.find(pRafterDetailTop);

String strDetailDown[]={T("|Detail A|"),T("|Detail C|")};
PropString pRafterDetailBottom(1, strDetailDown,T("|Rafter Detail Bottom|"));
int nDetailBottom=strDetailDown.find(pRafterDetailBottom);

if(_bOnInsert){
	showDialog();
	
	PrEntity ssE(T("Select a set of rafters"),Beam());
	if( ssE.go() ) {
		_Beam = ssE.beamSet();
	}

	_Element.append( getElement(T("Select bottom element")));

	_Beam.append(getBeam(T("Select ridge Beam")));

	TslInst tsl;
	String sScriptName= scriptName(); // name of the script;
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[0];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	//Parameters for clone tsl		
	lstPropInt.setLength(0);
	lstPropString.setLength(0);
	lstPropDouble.setLength(0);		

	lstPropDouble.append(dBmHeight);
	//lstPropDouble.append(dBase);
	lstPropDouble.append(dThick);
	lstPropString.append(pRafterDetailTop);
	lstPropString.append(pRafterDetailBottom);
	
	lstEnts.append(_Element[0]);

	for(int i=0;i<_Beam.length()-1;i++)
	{
		Beam bmTop=_Beam[i];	
		lstBeams.setLength(0);
		lstBeams.append(bmTop);
		lstBeams.append(_Beam[_Beam.length()-1]);
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
	}
	eraseInstance();
	return;
}


//one wall unless
if(_Beam.length()<1)
	return;
//

double dOff=0;



//--------------checking beam in the map
/////////fascia map
if(_Map.hasEntity("bmBottom"))
{
	Entity ent = _Map.getEntity("bmBottom"); //if exist is deleted
	ent.dbErase();
}
	
//verify if element is valid
	if (_Beam.length()<2)
	{
		eraseInstance();
		return;
	}
	
	Beam bmTop=_Beam[0];
	Beam bmRidge=_Beam[1];
	
	Element el=_Element[0];
	if (!el.bIsValid())
	{
		eraseInstance();
		return;
	}
		
	CoordSys cs=bmTop.coordSys();
	Vector3d vx=cs.vecX();
	if (vx.dotProduct(_ZW)<0)
		vx=-vx;

	Vector3d vz=bmTop.vecD(_ZW);
	
	vz=bmTop.vecD(_ZW);
	
	Vector3d vy=vx.crossProduct(vz);
	vy=-vy;
	_Pt0=bmTop.ptCen();
	
	vx.vis(_Pt0, 1);
	vy.vis(_Pt0, 3);
	vz.vis(_Pt0, 150);
	
	Display dp(-1);
	
	double dBmOrgLenght=0;// original beam Length
	double dBmOrgHeight=0;// original beam Height
	double dBmOrgWidth=0;// original beam Width
	
	if (_Map.hasDouble("dBmOrgLenght"))
		dBmOrgLenght=_Map.getDouble("dBmOrgLenght");
	else
		dBmOrgLenght=bmTop.dL();

	if (_Map.hasDouble("dBmOrgHeight"))
		dBmOrgHeight=_Map.getDouble("dBmOrgHeight");
	else
		dBmOrgHeight=bmTop.dD(vz);
	
	if (_Map.hasDouble("dBmOrgWidth"))
		dBmOrgWidth=_Map.getDouble("dBmOrgWidth");
	else
		dBmOrgWidth=bmTop.dD(vy);
	
	
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,2);
	vz.vis(_Pt0,3);
	
	Point3d ptCenter;
	
	if (_Map.hasPoint3d("ptCenter"))
		ptCenter=_Map.getPoint3d("ptCenter");
	else
		ptCenter=bmTop.ptCen();

	int nExecutionMode=1;
	
	if (_Map.hasInt("nExecutionMode"))
		nExecutionMode=_Map.getInt("nExecutionMode");

	_Map.setDouble("dBmOrgLenght", dBmOrgLenght);
	_Map.setDouble("dBmOrgHeight", dBmOrgHeight);
	_Map.setDouble("dBmOrgWidth", dBmOrgWidth);
	_Map.setPoint3d("ptCenter", ptCenter, _kAbsolute);

	//base of the metalpart in the front side (right)
	Point3d ptBaseMetalB;
	if (_Map.hasPoint3d("ptBaseMetalB"))
		ptBaseMetalB=_Map.getPoint3d("ptBaseMetalB");
	else
		ptBaseMetalB=ptCenter-vx*dBmOrgLenght*.5+vz*dBmOrgHeight*.5-vy*dBmOrgWidth*.5;

	ptBaseMetalB.vis(4);
	
	//Point3d ptBmExt=ptCenter+vx*dBmOrgLenght*.5;  //point located in the extream of the beam 
	Point3d ptBmExt;
	if (_Map.hasPoint3d("ptBmExt"))
		ptBmExt=_Map.getPoint3d("ptBmExt");
	else
		ptBmExt=ptCenter+vx*dBmOrgLenght*.5;


	ptBmExt.vis(7);

//	Point3d ptBaseYpos=ptCenter-vx*dBmOrgLenght*.5+vz*dBmOrgHeight*.5-vz*dBmHeight;  // point for the beam cut
//	Point3d ptBaseYneg=ptCenter-vx*dBmOrgLenght*.5-vz*dBmOrgHeight*.5;// point where the new beam is created
//	ptBaseYpos.vis(2);
//	ptBaseYneg.vis(4);


if (nExecutionMode)
{
	bmTop.setD(vz, dBmHeight);
	int nColor=bmTop.color();
	
	Element elBm=bmTop.element();
	
	//new beam creation and set it in the map
	Beam bmBottom=bmTop.dbCopy();
	//_Map.setEntity("bmBottom",bmBottom);
	
	double dDistToMove=(dBmOrgHeight*0.5)-(dBmHeight*0.5);
	double dDistToMoveBlocking=dBmHeight;
	
	double dAng=_ZW.angleTo(vz);
	double dAngX=_ZW.angleTo(vx);
	
	dDistToMove=dDistToMove/cos(dAng);
	dDistToMoveBlocking=dDistToMoveBlocking/sin(dAngX);
	
	bmTop.transformBy(_ZW*dDistToMove);
	bmBottom.transformBy(-_ZW*dDistToMove);
	
	Vector3d vzEl=el.vecZ();
	if (vzEl.dotProduct(vz)<0)
	{
		vzEl=-vzEl;
	}
	
	//Element Side
	PLine plOutWall=el.plOutlineWall();
	
	Point3d ptAllVertex[]=plOutWall.vertexPoints(false);
	Line ln (el.ptOrg(), vzEl);
	ptAllVertex=ln.projectPoints(ptAllVertex);
	ptAllVertex=ln.orderPoints(ptAllVertex);
	
	Point3d ptPlane=ptAllVertex[0];
	Plane plnZ(ptPlane, vzEl);
	

	Line lnBeamCenter (bmTop.ptCen(), vx);
	
	Body bd=bmTop.realBody();
	Point3d ptExtremeBm[]=bd.intersectPoints(lnBeamCenter);
	Point3d ptTop=ptExtremeBm[ptExtremeBm.length()-1];
	Point3d ptBottom=ptExtremeBm[0];
	ptTop=Line(ptCenter, vx).closestPointTo(Line(ptTop, _ZW));
	ptBottom=Line(ptCenter, vx).closestPointTo(Line(ptBottom, _ZW));
	
	ptBmExt=ptTop;
	_Map.setPoint3d("ptBmExt", ptBmExt, _kAbsolute);
	
	//Point over the inside of the element
	Point3d ptCreateBottom=Line(ptCenter, vx).intersect(plnZ, 0);;
	
	Beam bmBlockingDown1;
	Beam bmBlockingDown2;
	
	Beam bmBlockingUp1;
	Beam bmBlockingUp2;
	
	Beam bmAllNew[0];
	
	Vector3d vxNew=_ZW;
	Vector3d vyNew=vy;
	Vector3d vzNew=vxNew.crossProduct(vyNew);
	
	bmBlockingDown1.dbCreate(ptCreateBottom-vx*(dDistToMoveBlocking*0.5), vxNew, vyNew, vzNew, U(10), dBmOrgWidth, dBmHeight, 0, 0,0);
	bmBlockingDown2=bmBlockingDown1.dbCopy();
	bmBlockingDown2.transformBy(-vx*dDistToMoveBlocking);
	bmAllNew.append(bmBlockingDown1);
	bmAllNew.append(bmBlockingDown2);
	
	
	ptBaseMetalB=ptCreateBottom-vx*(dDistToMoveBlocking*0.5)+vz*dBmOrgHeight*.5-vy*dBmOrgWidth*.5;
	
	bmBlockingDown1.stretchStaticTo(bmTop, true);
	bmBlockingDown1.stretchStaticTo(bmBottom, true);
	

	bmBlockingDown2.stretchStaticTo(bmTop, true);
	bmBlockingDown2.stretchStaticTo(bmBottom, true);
	
	if (nDetailBottom==0)
	{
		Beam bmBlockingVeryBottom;
		bmBlockingVeryBottom.dbCreate(ptBottom+vx*(dDistToMoveBlocking*0.5), vxNew, vyNew, vzNew, U(10), dBmOrgWidth, dBmHeight, 0, 0,0);
		bmBlockingVeryBottom.stretchStaticTo(bmTop, true);
		bmBlockingVeryBottom.stretchStaticTo(bmBottom, true);
		bmAllNew.append(bmBlockingVeryBottom);
		
		ptBaseMetalB=ptBottom+vx*(dDistToMoveBlocking*2)+vz*dBmOrgHeight*.5-vy*dBmOrgWidth*.5;
	}
	
	_Map.setPoint3d("ptBaseMetalB", ptBaseMetalB, _kAbsolute);
	
	Line lnBeam (ptCenter-vz*dBmOrgHeight*0.5, vx);
	Point3d ptBottomBm=lnBeam.intersect(plnZ, 0);
	Cut ctDown(ptBottomBm, -_ZW);

	if(nDetailBottom==1)
	{
		bmBottom.addToolStatic(ctDown);
		bmBlockingDown2.addToolStatic(ctDown);
	}
	
	//Top Details
	
	bmBlockingUp1.dbCreate(ptTop-vx*(dDistToMoveBlocking*0.5), vxNew, vyNew, vzNew, U(10), dBmOrgWidth, dBmHeight, 0, 0,0);
	bmBlockingUp2=bmBlockingUp1.dbCopy();
	bmBlockingUp2.transformBy(-vx*dDistToMoveBlocking);
	bmAllNew.append(bmBlockingUp1);
	bmAllNew.append(bmBlockingUp2);
	
	bmBlockingUp1.stretchStaticTo(bmTop, true);
	bmBlockingUp2.stretchStaticTo(bmTop, true);
	
	if(nDetailTop==0)
	{
		bmBlockingUp1.stretchStaticTo(bmBottom, true);
		bmBlockingUp2.stretchStaticTo(bmBottom, true);
	}
	else if(nDetailTop==1)
	{
		bmBlockingUp1.stretchStaticTo(bmRidge, true);
		bmBlockingUp2.stretchStaticTo(bmRidge, true);
		
		bmBottom.stretchStaticTo(bmBlockingUp2, true);
	}
	
	if (elBm.bIsValid())
	{
		for (int i=0; i<bmAllNew.length(); i++)
		{
			bmAllNew[i].setColor(nColor);
			bmAllNew[i].assignToElementGroup(elBm, true, 0, 'Z');
		}
	}
	
	
	_Map.setInt("nExecutionMode", 0);
}	
	
//	eraseInstance();
//	return;
	

	double dTotLenMP=abs(vx.dotProduct(ptBaseMetalB-ptBmExt));		//total distance between (ptBaseMatal part and the extream of the beam)
	double dSumMet=(U(297)*2)+dOff+dOff;// metal part total length
	int nPointsMP=dTotLenMP/dSumMet;
	
	double a=dTotLenMP-(dSumMet*nPointsMP);
	while(dTotLenMP-(dSumMet*nPointsMP)>U(50))
	{
		a=dTotLenMP-(dSumMet*nPointsMP);
		dOff+=5;
		dSumMet=(U(297)*2)+dOff+dOff;
		nPointsMP=dTotLenMP/dSumMet;
	}
	//points where the metal part will be located
	Point3d ptMetalParts[0];
	
	for(int j=0;j<nPointsMP;j++)
	{
		Point3d ptMp=ptBaseMetalB+vx*dSumMet*j;
		ptMetalParts.append(ptMp);
	}
		
	for (int k=0;k<ptMetalParts.length();k++)
	{
		//creating the metal parts
		Point3d ptTopHd0=ptMetalParts[k]+vx*U(57);
		Point3d ptTopHd1=ptMetalParts[k]-vz*U(38);
		Point3d ptTopHd2=ptTopHd1+vx*U(55);
		Point3d ptTopL3=ptTopHd2+vx*U(153)-vz*U(210);
		Point3d ptBottHd4=ptTopL3-vz*U(17);
		Point3d ptBottHd5=ptBottHd4+vx*U(19)-vz*U(23);
		Point3d ptBottHd6=ptBottHd5+vx*U(70);
	//	ptBottHd6.vis(3);
		Point3d ptBottHd7=ptBottHd6+vz*U(40);
		Point3d ptBottHd8=ptBottHd7-vx*U(56);
		Point3d ptBottL9=ptBottHd8-vx*U(153)+vz*U(210);
		Point3d ptTopHd10=ptBottL9+vz*U(11);
	
		//creating base point for the  mirror
	
		Point3d ptBaseMirror=ptBottHd6+vx*dOff-vy*dThick*.5;  
	//	ptBaseMirror.vis(3);
	
		PLine plMet;
		plMet.addVertex(ptMetalParts[k]);
		plMet.addVertex(ptTopHd1);
		plMet.addVertex(ptTopHd2);
		plMet.addVertex(ptTopL3);
		plMet.addVertex(ptBottHd4);
		plMet.addVertex(ptBottHd5);
		plMet.addVertex(ptBottHd6);
		plMet.addVertex(ptBottHd7);
		plMet.addVertex(ptBottHd8);
		plMet.addVertex(ptBottL9);
		plMet.addVertex(ptTopHd10);
		plMet.addVertex(ptTopHd0);
	
		///sumar las distancias de cada metal part luego los dos offsets mas otro metal part
		plMet.close();
	//	plMet.vis(-1);
	
		Body bdMetPart(plMet,-vy*dThick,1);
		//if(nSite==0||nSite==2)
		{
			dp.draw(bdMetPart);
		}
		//--------body for the left side
		Body bdMetPartL=bdMetPart; 
		bdMetPartL.transformBy(vy*(dBmOrgWidth+dThick));
		//if(nSite==1||nSite==2)
		{
			dp.draw(bdMetPartL);
		}
		///------------------------------------
	
	
		// mirror in the right side of the beam
		bdMetPart.transformBy(vx*dOff);
			
		CoordSys cs2(ptBaseMirror,vx,vy,vz);
		cs2.setToRotation(180,vz,ptBaseMirror);
		bdMetPart.transformBy(cs2);
		//if(nSite==0||nSite==2)
		{
			dp.draw(bdMetPart);
		}
		
		// ---------body for the left side 
		Body bdMetPartLMirr=bdMetPart;
		bdMetPartLMirr.transformBy(vy*(dBmOrgWidth+dThick));
		//if(nSite==1||nSite==2)
		{
			dp.draw(bdMetPartLMirr);
		}
	
		//setDependencyOnBeamLength(bmTop);
	}




#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`&0`9`#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#NM*T5]>U+
M5C)J-U"(+EE41OD');_"M;_A!1_T&;[_`+ZH\%?\A#7O^OL_S:NOI@<A_P`(
M*/\`H,WW_?5'_""C_H,WW_?5=?12N!R'_""C_H,WW_?5'_""C_H,WW_?5=?1
M1<#D/^$%'_09OO\`OJC_`(04?]!F^_[ZKKZ*+@<A_P`(*/\`H,WW_?5'_""C
M_H,WW_?5=?11<#D/^$%'_09OO^^J/^$%'_09OO\`OJNOHHN!R'_""C_H,WW_
M`'U1_P`(*/\`H,WW_?5=?11<#D/^$%'_`$&;[_OJC_A!1_T&;[_OJNOHHN!R
M'_""C_H,WW_?5'_""C_H,WW_`'U77T47`Y#_`(04?]!F^_[ZH_X04?\`09OO
M^^JZ^BBX'(?\(*/^@S??]]4?\(*/^@S??]]5U]%%P.0_X04?]!F^_P"^J/\`
MA!1_T&;[_OJNOHS1<#D/^$%'_09OO^^J/^$%7_H,WW_?5==11<#D?^$%7_H,
MWW_?5'_""K_T&;[_`+ZKKJ*+@<C_`,(*O_09OO\`OJC_`(05?^@S??\`?5==
M11<#D?\`A!5_Z#-]_P!]4?\`""K_`-!F^_[ZKKJ*+@<C_P`(*O\`T&;[_OJC
M_A!E_P"@S??]]5UIHHN!R7_"#C_H,WW_`'U1_P`(./\`H,WW_?5=3/*L$$LS
M9*HI8@>W-9L>M22Q+(FDWQ1@""%7D?G1<#(_X0<?]!F^_P"^J/\`A!E_Z#-]
M_P!]5M?VM/\`]`B__P"^5_QJ:QU%;UYT^SS020D!DE`!Y&1TS1<#G_\`A!U_
MZ#-]_P!]4?\`"##_`*#-]_WU76447`Y/_A!A_P!!F^_[ZH_X08?]!F^_[ZKK
M**+@<E_P@X_Z#-]_WU1_P@X_Z#-]_P!]5UE%%P.3_P"$'7_H,WW_`'U1_P`(
M.O\`T&;[_OJNLI*+@<G_`,(0/^@S??\`?5'_``A`_P"@S??]]5UE%`')_P#"
M$#_H,WW_`'U6/X@T-]"AM9XM3NY3).$*N^`!R:]$KD_'O_(.L?\`K[7^1I@Q
MW@K_`)"&O?\`7V?YM77UR'@K_D(:]_U]G^;5U])@%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%!H`#2444`%%%%`!1110`4444`%(:*
M*`"BBHYYX[:WDGE;;'&I9B>P%`$.I?\`(*O/^N#_`/H-4)I)(?![R1N4D6SR
MK#@@[:NWSB31[IP"`T#G!&#]TU3B^S7OAU+-[F-/-MA&2'&1D4`9'A/4+J:]
MEMKBXN&1K>.5$N0-Y)^\RGNN:V[#_D-:M_O1?^@"J6E:3;:==+<S:K]KECB$
M$1D95$:>@Q5S3G5]8U4HZL-T6"#D?<%`&I14(N8C>-:[B)5028(P"#D<>O\`
M^JIJ`"DHHH`***2@`HHHH`****`"N3\>_P#(/L?^OI?Y&NL-<EX\_P"0?8_]
M?2_R-"!C_!7_`"$->_Z^S_-JZ^N0\%?\A#7O^OL_S:NOH8!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%&:0GTH`":*KM=1YVIF1O[J#/_`-:D
MVW$OWF$2^B\G\ZCG734KE?4LT4T#&!G./6G59(4444`%%%%`!2444`%%%%`!
M65=_\3#4TL1S!!MEN/<_PI_7\JN7UVME9O.5W$#"H.K,>@_$U'IMHUG:`2MN
MGD)>9_5CU_PH`ML%="C+E2,$'H:I?V+IG_/A;_\`?%7C@#)Z"L^35(=YCMU>
MZDS@K$,@?5N@J)U(P^)E1C*6R'?V+IG_`#X6_P#WQ4]M9VUFK+;0)$&.2$&,
MFL^*_P!1-S,KV4;K'MW+')\PR,]^#^E6X-1MIV$8<QR_\\Y!M;]>OX5G#$0E
MIMZZ?F7*C./_``-2+5(9`D=[;J6N+4EPHZR+_$GXCI[@5=AFCN((YHFW1R`,
MK#N#3ZR[3_0-1DL3Q#.3+;GL#U=/ZCZGTK<R-2BBDH`****`"BBB@`HS29HH
M`*Y/QY_R#['_`*^E_D:ZS-<GX\_Y!]C_`-?2_P`C0@8_P5_R$->_Z^S_`#:N
MOKD/!7_(0U[_`*^S_-JZ^A@%%%%`!1110`4444`%%%%`!1110`4444`%%!JO
M)<QQML)R_P#=49-)M+<:3>Q8J.21(U+.RJH[DU4N+AH;>2>>1+6!`2SN<D#^
M0_6N,U/XAZ7:,1IUO)?3C(\V4[5'TSS^``HBIS^!&U+#SJNT5?\`KN=OY[R?
MZF(D?WG^4?XFE^SEQ^_D+C^Z.%_^O^->=:=\3;^>Y2&;3K5V8X&V7R@/Q8D5
MZ!;O<W4"2-Y4&X9Q&_F?^/8`_2BI1E#X]2JV'J4?B5BRS16Z#)5%'`["HO.E
MDXAB./[\GRC\NO\`*GI;11G<`6;IN8[C^9J:HLWY&%T1Q(ZC+ON)]!C%2T45
M:5B0HHHI@%)110`4444`%%4I]2MH'\K>99O^>40W-^G3\:CSJ5WT"649]?GD
M/_LH_6LG6C>T=7Y?U;[S14W:[T7F37AM$$4]VR*(VW(7;&#_`(U2EU<M)'%`
MBH96VQO<ML#G_97[Q_*O/=>\8O;:A/;Z6JEXV*&]F/F2,1_=SP!7*)?WTVJ1
M7AEFN+M9%9"6+,Q!'']*WAAJTU>;Y5Y;_?\`UZGIT<MO'FE^/]?K\CW,:89_
MFO[AY^_ECY8Q^`Z_C5U$C@CPBHD:CL,`5FVVH7>HVT<MI;>6CJ#YMQ_11S^>
M*9;6?VN>Z%_(UR89`H5N$^ZI^Z.._>N%3C%I4XW;ZO\`SW_0X91D[^T=K=%_
MEL.L[ZTDU:\5;B(ERFW##G"CIZUH3VT%RFR>)9!Z,,XJC%:P37U_#)#&\8,>
M%*\#Y:CF@GLKBVCLKAE65ROES?.@PI/'<=/6E"4HP?/&ZN_QEV8Y1BYKE=G9
M?EY$_P!AN+8?Z%=':/\`EE-\Z_@>HJ)[V)V3[?;&,PR`B1#O16'N.1^.*2ZU
MA].M9);^U=-BD[X_G5C_`#&?<5XQ%KVIV^HS7\%W)%/-(7?:<@YSP1T(]JZ:
M%#VB;I2M;H_\NGRL=&'PLZZ;E]__``5_P3WN.6.9!)$ZNAZ,IR#3J\R\/>+X
MK^_AM;V$6ES*0JW5LVP$_P"TO3GUKO?,U"U.)(TNXQ_%'\CC_@)X/X$4YNI2
M=JD?FM?^"<];"RI2Y6_O_JQH455M]0MKES&DFV4=8I!M<?@:M4XSC-7B[G-*
M+B[-!29HS15""@T&DH`*Y3QY_P`@^Q_Z^E_D:ZLFN3\=_P#(/L?^OI?Y&A`2
M>"O^0AKW_7V?YM77UR'@K_D(:]_U]G^;5U]#`****`"BBB@`HHHH`***.*`"
MBH99XXL;V`)Z`<DU'OGD_P!6@C7^])U_*I<TM!I-EAF"J2<``=35?[0'X@0R
M?[71?S[_`(9H%LA.Z0M*V>"_3\NE.>YB1]F[<_7:HR:EM]=!I+IJ-\F63_72
MD#^['\H_/K_*G_N;:(GY(DZ^@J%WN"4&%B5CCGYF_P`!^M)-;HH1SEW\Q/F<
MY/7]/PJ;VNXK[RK7T;&7D@N+*:,0&2)D*MO^52#^I_*N;L?AKHMM$PN?.NW(
MQEG*`?0#^N:ZV[_X])?I4_>M(2G%M7+C6G"-H.USSZ_^%MI)EK"^EA/79,H<
M?F,'^=83>$?%VA.9+"1W7J3:3=?JIP3^1KUZBNA5YK1ZFT,PK)6E[R\SR2#Q
M[XDTJ41:E;+*>ZSQ&-\?A_A71V'Q.TFXPMY!/:L>IQO4?B.?TKLI[>&YB,<\
M4<L9ZJZ@@_G7/W_@/P_?9/V0V[G^*!MOZ<C]*?/3E\2MZ%>VPM3XX6?D:UAK
M6FZFH-E>P3G&=JO\P_#J*T*\EU[P):Z.AG37((QG*K<_*WX$9)/X5A6/BW7-
M-;;!J4KQC^&4[U/_`'UR/PIJBI:P9HLOC57-1E=>:L>[TE>4>&/%6M:EXNMC
M=32S0ON1XHUPB`]\#T..3GC->J2N(XFD()"C.`,FLJD'!V9QXC#RH249;CZ9
M)(D:%Y&55'5B>E4//O[O_40"VC/_`"TGY;'L@_K3H],A+"2Z+W4@[RG('T7H
M*YO:RE\"^;T7^?X$<BC\3^[7_@"?VEYY*V,#W/\`TT^[&/\`@1Z_AFC[%<7/
M-[=':?\`EC!E%_$]3^E6IKF"T3=-*D:].3BJGVVZN?\`CRM3M/\`RUGRB_@.
MI_2LI<M[5)7?9?Y+]="XWM>"LN[_`,_\BW!;P6L>R&-(TZX48S7-^+_$`L=!
MNOL+&6<X0O&,B+/<D<"MG^S3/\U]<27'_3,?)'_WR.OXDUQ'Q)U5+:UM]%M@
MJ!L2RJ@P`HZ#^M=%",Y3244E_7;1?B;8:G&=9)^]^7^9RGA/P^?$.L"WD+BV
MC&^9U.#CL/Q->P:7H&EZ,,6-G'$V,&0C<Y_X$>:R?`FB'1]`1YEQ<W6)9`>H
M'8?E74CJ*Z:U1RE9;%8[%2JU'&+]U%#1O^01;_[M%C_Q^:C_`-?`_P#0%HT7
M_D$6W^[18_\`'WJ/_7<?^@+7G4_@I?UT9C/XJG]=0M?^0I?_`%C_`/0:6\_X
M_P#3O^NK?^BVI+;_`)"E_P#6/_T&B\_X_P#3O^NK_P#HMJ?_`"[_`.WO_;A?
M;_[=_P#;0U/_`%5O_P!?,7_H8K/U;PCHNL;GGM1',<_O8?D?_`_B#6AJG^JM
M_P#KZB_]#%7>];0;5637E^HE.4(Q<7;<\)\2:'+X>UEK7>SQD!X92.2/\0:]
M4\)>(4UC1K<W#A;M1L<,>7(_B'KFJ?Q!T7^T]"-U"N;BSS(`!DLG\0_K^%97
MPZO[>_TV;1[M$D,),L889RIZ_D:[*KE4H\T=T>A5FL3A5.6\=SO+BU@NEVSQ
M)(!TR.1]*J_9+JVYM+HL@_Y97'S#\&^\/UH^PW%OS9W3!?\`GE-\Z_@>H_,T
M'47M^+ZV>$?\]$^>/\QR/Q%>9)PO>HN5]_\`@K]3SXJ5K0=UV_X#_0/[2\@X
MOH'MS_?^]&?^!#I^.*NI(DBAXW#J1D,#P:2.6*=`\;JZ$=0<@U4?2X-QDMV>
MVDZEH3@'ZKT-:+VD5=/F7W/_`"?X$>X]'H_P_P`_S+U(35#S+^U'[R);J/\`
MOP_*_P#WR?Z&KR-O16P1D`X(P15PJ*6EK,F4'$6N4\=_\@^Q_P"OI?Y&NKS7
M)^._^0?8_P#7TO\`(UHB27P5_P`A#7O^OL_S:NOKD/!7_(0U[_K[/\VKKZ&`
M4444`%%&:CDFCB7+L%'O2;2W#<DS2$@`DG@=:IR792,R86*,#)DF.T"L`^,/
M#ANC#/JBR$'DE2(_\*2<I?`KFL:,Y;(Z(W2$E8@TK="%[?CTH\N>7F1Q&O\`
M=CY/YU7M=7TV]BW65U'<*.`(3N_E5C-S*/E580>[<G\JA[VE]PFG'I;U'K'#
M`"P"KGJQ/)_&F?:#)Q!&7!_C/"__`%Z5;6,$,^9&]7.?_K58%-1?H3=>I6\B
M23F:4X_NI\H_/K4R1I&NU%"CT`J2DJE%+43;9#/UA_ZZ"DN?N1_]=$_F*6;[
MT/\`UT%)<_<C_P"NB?S%1+9E+H%W_P`>DG^[4_>H+O\`X])/]VG2SQQ??<#V
MZYJKI2=_+]16O%6_K8ES2$@*23C'<U6\R:7_`%<>Q?[TG'Z4OV4,0TS-*?0\
M+^5',W\*#EMN!NE8XA5I3W*]!^/2CRYI.99`H_NI_C2O<Q1D("6;^Z@S2?Z3
M+_=A7\V_PJ'KN[^@]O(IWNBZ/<J7O;*V<XP7D4;C_P`"ZUAS^!M`NO\`CWT^
M6,==RRE0?SR:ZE+:.-MY4L_7<QR?_K5/6L95%L[+R-(UYP^&3^\I:;I5EI-N
M(;*VCA7OM')^IZFKM%%-N^YBVY.[*=SJ$=O((0LDLQ&1'&N3C^E0E=1NN79+
M./T7#R'\>@_6M+O25BZ;D_>EIV6G_!+4U%:+4IP:;;0/Y@0R3?\`/64[F_,]
M/PJY116D81@K15B)2<G=LCGGCMK>2>5L1QJ68GL`*\>T>WE\9>-WN9P3`'\Z
M0>B#[J_C_C75_$O6?L>DQZ;$V)+LY?!Z1CK^9XJYX`T3^R]!6YE3%S>?O&SU
M"_PC^M=4/<@Y=6>C0_<8=U>LM$=:`!P!C`QQVH'444#J*YSS2CHO_((MO]VB
MQ_X^]1_Z[C_T!:HZ;J4$.F6\*;YI@O\`JXEW,/KZ5)!:ZA)+<.TBVD<S[]J_
M,XX`Z]!TK@IU$X4U'5KMZ?<=<X-2GS:7[^OWEJV_Y"E_]8__`$&B\_X_]._Z
MZM_Z+:J-OI<1U"["S7"2(4Q().?N]^QI\T>HQ3V\KJEU'"S-E!M<Y4CIT[]J
M%.?)K'[737[0.,>?1].NGV2WJ?\`JK?_`*^8O_0Q5T5CW6H6]RL")(1*+F+,
M<@VL/G':MCIUKHI3C.<G%WV_4QJ1<8)-=Q&`92K#((((]:\<N8Y/!/C@/&#]
MG5]Z#L86ZC\.1^%>QFN-^(NB_P!H:*+^),SV66.!R4/7_&NVC*TK/9G1@:JC
M4Y)?#+0Z^.1)8DEC8%'`96'<'I3LUQOPZUD7^AFQD?,]F<#)ZH>GY=*[*LYQ
MY9-'-6I.E-P?0I2Z9;LYDBW6\O7?"=I/U'0_C3-VHVWWU2[C'=/DD_+H:OFB
MN=T8[QT?E_EL"JO:6OK_`%<KVUY%=%@F]73`9'7:1^=6,TA)HK2*:7O;D.U]
M`KE/'?\`QX6/_7TO\C75YKE/'7_'A8_]?2_R-4A$O@K_`)"&O?\`7V?YM77$
MX!-<CX*_Y"&O?]?9_FU=<WW3]*&!BV^L7UW")X-'=XF)"L9U&<$C^E3?VCJG
M_0%?_P`"$JOIUXFG^$Q=R'"Q)(Y]\,U87@_4&74WMIKQ;A[Z+[3P^[RY,G<O
MMQ0!T,6I3W$\EK+:O:S)L)_>!\ACC@CZ5HK###F0XR.KN<G\ZR9`Q\0W.UMI
M,</.,X^8U?FMU!B9RTC>8O+&L9MJ3=C2*TW//?$'AC7M=\1SB*X>:P8ADDF?
M$<?JH'?%9%_\/->LLF**.[0=#"V#^1KV;%.KLC7FDD=<,QJP222LCQJQ\6Z_
MX:Q;W-E&(EXV30^63_P(=?UKI]/^*&G3@"^M9K<X^\GSK_C7<RPQSIMEC213
MV9<BN>O_``+H%_DM9"!SSO@;8<_RI\].7Q*Q3Q&&J_Q(6?=&C8>(M)U(#[)?
MP2'^[OP?R-:M>97WPL=29-.U+)'(69.?S%9PLO'/AO\`U)N)(5Y_=MYR?D>:
M/90E\,A?5:-3^%4^3T/7<T5Y=9_$V_MF$6J::&(X)3,;?D:TKOXHV"P*;.SG
MDF/42855_P`:ET9KH9O`8A.W*=S.1NB]-XJ">99-J1`R.'5OEZ#!]>E)!'%>
M017#2&:-U$B=A@\CBI)KNVM`%=U4\`*.3^5<C3=[Z'.M[+5B-%+<*5E81H1@
MJG7\ZD$<-N-_RKZLQ_K65)K#2;?)4(A(&]N3STX^I7_OH5J+:H&W-F1O5SG%
M%M=%\V.2<5[V@GVEI#B&-F']X\"CR'DYFD)']Q>!5GFDJ^2_Q.Y'-;88B)&,
M(H4=<`4^BBK2ML2%%%%`!1FC-)0`4444`%(SK&C,Q`51DD]A02`I)(``SSQB
MO+O&?CC[8)-+TIR(,E9IQ_'[+[>]7"#F[(WP^'G7GRQ*$0;QOX]+L";16S](
MEZ?G_6O6Y)(;6(%V2*-1@$G`%>5_#C3[Z6_NKJVE$-NL8C9]N[)/.!]*]+BT
MNW1_,D#7$W]^4[B/PZ"EBI34^2"V.S'\BFH7TBMAG]HRS\6-L\HZ>;)\B?XG
M\*/[/FN.;ZY:0'_EE'\B?XFIKC4+:U(1Y,R=HT&YC^`J`2ZC=<11+:1_WY?F
M<_\``>@_&N%\K=I/F?9;?=_FSD7,E>*Y5W?]?D6PMO90\"*",?1165<^([=<
MBT1KAO[P'R^OU/'./3I3-5TB)[,;Y999WD1?-=N5R0.!T%8MOITC2PQ"XP'5
M!PO3<7`Q]"F0>V35KVKTY;+RM^NWW,UITJ37/*5V6H]8O(9);M1%*TI3,0'&
M<<#=[C[IZ-TZUJV?B2PNCL=O(DXR).`<^]<]'!,T$<QF4[QDJ8Q@AH3(R_0E
M>GKS3%TYI1$SS`EVV-E<[OWPBY]<@Y_`4^1P7[M27K9K\[_B;SI4I?%^%_\`
M([6XM;:]C431I*O4'KCZ&JOV.[MAFTN2ZC_EE/\`,/P;J*IZ5II7387M[J6*
M4;E)SN5B&(Y4_2KGVN\M>+NVWH/^6MOR/Q7K6;M\52/*^Z_S7ZZ')9IN,)77
M9_Y/]-15U,0D+?0/;-_>/S(?^!"KA\JYA()62*12"0<@@TR&YM[Q"89$D7H5
M'./J/\:KOID2N7MG>VD/>,X4GW7I6D742O%\R_'_`"?X&;4&[/W7_7S_`#/+
M[4OX*\>&)\BU9]I/K$W0_A_2O7<@\@@@]".F*\F^(UM?)JMK-=E'C:+8DB+C
M)!YS[UK^#/&RNL>EZK(%<`+!.>`P[*WO[UZ$HNI!5$M3T<51E6I1KQU=M3T*
MC-!S25SGDA29HHH`*Y3QT?\`0++_`*^E_D:ZJN5\<_\`'A8_]?2_R-"!DW@K
M_D(:]_U]G^;5US?=/TKD?!7_`"$->_Z^S_-JZ^A@<C;3Z+>^'8;"^U&",!R7
M3S@I.')P:N3R^&YKFVN!?V44EO)YBM%*JY]CZBM[R8_^>:?]\BCR8_\`GFG_
M`'R*`,&"[MKS7[F2VGCF0)"-T;A@#N/I6U<_\LO^NBTDZ*JQ[5`_>KT'O2W/
M_++_`*Z+64NII'H6**,TQW1$+.ZJH[D\"M3,?FD)JKY[OQ#$6']YOE'^)I?L
M[/\`ZZ4O_LK\J_XU'/?X45RVW%>YC#%5S(_3:@SC_"H+J+4+FW9;>X6T<]'V
M"0C\^*L&2"V`3*IQPH')_`4W?/+]Q!&/[TG)_(4N:SU?R0UIJE]YYUJWP\UF
M[F>YDUF&ZD/\4RE"!]>:AT?X<RO)OU*8.JGB.W8A6^KD#CZ"O3!:J2&D+2-U
MRYSC\.E3@8&!TK;V]5JVWY_Y'9_:%91Y4_PL8\UI<6FEQV]B0HC`CBB5MH`^
MIR:HQVI=FC#+"Y);RY&VN.I_''R],_=%;E[YOEQ^3L\S>-N_I55]-:X&;Z**
MZ[A9'^4?1=N/QZUBK*3=W^9C&H[:F2\,CJPAB2>/C<R'"`?7OQTQG[J^E=56
M1-!>00-Y4B^3CYDED+X'L<9_/-:YIIWD]>WZD59<R7]=@HHHJS$****`"@F@
MFDH`****`"HIWD2$F*,2..BEL`_C4A-%)JZ!'&^-+76)/#-Q,MT%$?S2P0K@
M%._/4XZUYII>A:EK!)LK8M&/O3.=L:_5C_2O<+M;N5C!#%"(V&&DE^8<]MO>
MHH='MU1!.3/L^ZC`!%^B#@44L1*G'DA&[[O^KOY:'IT,;[&G9I7\OZ_4SM!2
M#1](AT_3XFNW0$R2)PA<]3N/],UI?9;VZYN[KRD/_+*WX_-NOY8J^`%4```#
MICBEK)TY3=ZDK^FB_KYG%*M>3DEJ^N[(+>SM[1<00JF>X')_&IZ**UC%15DK
M&3;;NREJ?_'O%_UWC_\`0A6):_\`'U9_[L'_`*'-6WJ?_'O%_P!=X_\`T(5B
M6I_TJS_W8/\`T.:M8['12^!E:+_D'6_^ZG_I(]20?ZNV_P"NQ_\`2Q:CB_Y!
MT'^ZG_I(]20?ZNW_`.NQ_P#2Q:MFTM_Z\S>TG_D&Q_[S_P#H;5=JEI/_`"#H
M_P#>?_T-JNUB]SBG\3]2K/I]M<,'9-DHZ21G:P_$5#MU&U^XZW<8[/\`+(/Q
MZ&K]%8NC%NZT?E_7YE*HTK/5>9S>OV]IXAT>73W)M[O[T*S#:0XZ>QSTXKR*
M_P!,O=+F\F^M9('[;QP?H>A_"O?9H8KA#',BNA[,.*S;O18YK<P*ZO`1@V]R
MOF1G\^1^%:TJ]6CHUS+RT?\`E^)WX3&QHKEZ?UM_PWS,;P>VN/X<@N)IHYE;
M/E1S##%!T^;_`!S75H69`638Q`RN<X-5;%I%06[V@@6)0%*-E"/;O^=7,U":
ME)S5]>AQUY\TV[)>@4E%&:LP#-<IXY_X\+'_`*^E_D:ZJN6\<_\`'C9?]?2_
MR-"!DW@K_D(:]_U]G^;5U]<AX*_Y"&O?]?9_FU=?0P"BBB@"O<](O^NB_P`Z
MCNID!C7.Y@ZMM49./I3KM0Z1@D@>8O0X/6G9@M4Q\D8)Z#C)_P`:QE>[+6R&
M_P"D2C@"%??YF_P'ZTJVZ*=[9=Q_$YSCZ>E)YLTG^JCVK_?DX_3K^>*/LPDY
MF=I?]D\+^7^.:-]E<-O(#<J>(092./DZ#\>E'ES2?ZR0(O\`=CZ_]]?X`58`
M```&`.,4M7RM[LF]MB*.&.('8H!/4]S4E+15));"W"BBBF!#/UB_ZZ"IJAG^
M]%_UT%2U*W8WLB"\_P"/27_=J>H+O_CTD_W:GH7Q/Y?J/[*"BBBJ)"@FBDH`
M****`"D)H)HH`****`#-)110`4444`%%%)0!3U,_Z/%_UWC_`/0A6':_\?=G
M_NP?^AS5N:G_`,>\7_7Q'_Z%6':_\?5G_NP?^AS5I'8Z:?P,KQ?\@Z#_`'4_
M])'I\'^JM_\`KL?_`$L6HXO^0=!_NI_Z2/4D'^KM_P#KL?\`TL6K9N]_Z\S>
MTK_D'1_[S_\`H;5=JEI7_(.C_P!Y_P#T-JNUB]SAG\3"BDHI$A244A-`"YI*
M*,T`&:2BDH`*Y;QQ_P`>%E_U]+_(UU&:Y;QQ_P`>%C_U]+_(T("QX*_Y"&O?
M]?9_FU=?7(>"O^0AKW_7V?YM77T,`HHHH`@FB\Y`I9EP0P*XSQ1';QQMN5/F
MZ;B<G\S4U%3RJ]QW=K"8I:**H04444`%%%%`!11FDH`AG^]%_P!=!4U0S_>A
M_P"N@J:HCNQO9$%W_P`>DG^[4]07?_'I)_NU/FFOB?R_4;^%!11251(4444`
M%(3110`444F:`%I***`"BBB@`HHI*`#-%%)F@"GJ?_'O%_U\1_\`H0K$M?\`
MC[L_]V#_`-#FK;U/_CWB_P"OB/\`]"%8EK_Q]V?^[!_Z'-6D?A.FG\#*T1_X
MEMO_`+J?^DCU)!_J[?\`Z[?^WBU%%_R#8/\`=3_TD>I8/]7;_P#78_\`I8M6
MS>6_]>9O:5_R#8_]Y_\`T-JN52TK_D'1_P"\_P#Z&U72:Q>YPS^)AFDHI":1
M($T444`%(:*2@`I,T9HS0`5RWCC_`(\;'_KZ7^1KJ*Y?QQ_QXV/_`%]+_(T(
M&6/!7_(0U[_K[/\`-JZ^N0\%?\A#7O\`K[/\VKKZ&`4E%%`!1110`4444`%%
M%%`!2$T9HH`****`(9_O0_\`705-44REC&0.C`FI:E+5C>R(KE2]O(JC)(P!
M4E%%.VMPOI8***,TQ!2444`%%%)0`$T444`%%%%`!1124`%%%(:`#-%%)F@"
MEJK!+:)B<`3QDGT^85@VT\0NK0EP`%A_]"EKJBJN,,H(!!P1D4P0P@@B)`1C
M!V].M%Y+1&T*D8QLT<?%-$-/@!<9"ID?]NKC^=20SQ!+<%QQ*2?I]K4_RKJQ
M;P@`>3'@=MOMC^5!ABX_=)Q_L_C_`#YI\T_+^OF:/$1?1E722#IL9!R"SD'_
M`($U7::JJJ@*H`'0`8%*:1SR=VV&:***"0I,T9I*`"DHH)H`,TE%%`!7+>-_
M^/&R_P"OI?Y&NHS7+^-_^/"Q_P"OI?Y&A`RSX+_X_P#7O^OL_P`VKKJY'P7_
M`,?^O?\`7V?YM774,`HHHH`****`"BBB@`I,T9HH`****`"BBB@`-)110`44
M4&@`-)13'D2/&]U7)P,GK1>P#Z**2@`HHHH`****`"C-!-)0`449I*``T9HI
M*``FBB@F@`)I**KW%W%;D*Q+2-]V-!EF_#^II2DHJ[&DV[(L<U''-%*6$<B.
M5.&"MG%53!<7?-RWE1'_`)8QMR?]YOZ"H$L87O;CRP860)L:/Y2./\\&L75G
M=6CH^_\`7YFBA&SNS3HJE]IGM>+I-\8_Y;1KT_WE[?45:219$#QN'1N0P.0:
MTC-2TZD2BUKT'4$T&DJR0I**":`#-)110`4A-%)0`5R_C;_CRL?^OI?Y&NH)
MKE_&O_'C9?\`7RO\C0@9:\%_\?\`KW_7V?YM775R/@O_`(_]>_Z^S_-JZZA@
M%%%%`!1110`4E%%`!1110`4449H`,TE%%`!112$T`*::S!%+,0`!DDG@53DO
MU\PPVR^?,."`?E7_`'CT'TZTBV+3MOO9!,1R(P,1J?IW^IK)U+Z05_R-.2VL
MM/S`W<MR<62!EZ>>_"#Z=V_E[T^&R2*03RLTTX'^L?M]!T'X437L<3^3$K33
MX_U4?)'U[`?6HQ:2W7S7K@I_SPC)"CZGJW\O:LMW_,_P7]?-E[+LOQ?]?)%N
M.6.9-\;JR$\,IR*?2*JHH"@!0,`#@"EKI5[:F#\@HHHI@%!-!-)0`4&BDH`*
M**2@`HHI">"3P!0`4R6:.",R2NJ*.Y.!FJK7K3N8[%!(<X,I.(Q^/?Z"O._$
MGC":&^FM+%MTT1*-=O@D'TC7HH]^34P<JKM25_/I_P`'Y'50PLZLN4[[[>UY
M=_9(95MV*[L.?WI7U"=A[G\JN06T5N#Y:DLQRSDY9OJ:\.TNZU)=:BN[+S9K
MU6W9Y8MZ[O8U[-"+K4(4DG/V:)U!\J-LL?JW;\/SI5:2I26O-+^ON7X^IOB\
M*Z-E?1DTMZHD,,*&>8<%5.`O^\>@_P`\53B-]'>W+D12GY-\8&T]/X2?Z_I5
MFPB2%KJ.-`B+-@*!C'RK3H#_`*==?\`_D:YVI3<92=G?IZ/[SFNH\R2Z=?D2
M0745QN"DAUQNC<88?A43V6UVEM7\B0\L`,HQ]U_J*COH$GNK16R#N;YE."/E
M/>JFJW>I:;I\OD1_:YF4K"PX;=@_>'?\*IRNVJBV=K_=]P1@VU[-[]'_`%8G
MM]9MI)Y;:62-)XCM?:^Y0>._;Z''XUH^]>!I<W=I>-,LLL=SN)9CPQ)ZY^OH
M:[[PCXHN=1N!8,$$X0LJDG9(!UQW4_3CV%=<Z-2FN9>\OQ_X/R_$[<3EW)'G
M@SOC256AO$D?RG5HIASY<G!/T[$>XJSS6<9*2NCRY1<79A244AJA`31FBFF@
M!<UR_C7_`(\K'_KY7^5=/7,>-?\`CQLO^OE?Y&FA%OP7_P`?^O?]?9_FU==7
M(^"_^/\`U[_K[/\`-JZZDQA1110`4E%%`!1110`4449H`,TE%%`!1FHI[B*V
M3?,X4=!GO]*J;KN\^X#:P?WB/WC?0=OQK.51)V6K*4&U?9$]Q>Q6Y"<O*WW8
MT&6/^?6N(\8>*[W2Y5L_L[))(@8#.%`]V'+'V'YUVT<-K80LPVH/XI'.2?J3
MUKG?$6EP>)UM(GB>.-9<+<XP2#U`'H?>H4H*2]L_DOZ_X!UX5TU43DKKO_7_
M``YY++J%[/<_:&N9?-'1D8KM'MC&!]*U-/\`&&LV<L8DU"YFMP?WD;/EF'LQ
MY'US7KFF>'=+TBV,%K:QX(^9W7<S?4FH;WPEH-]DRZ;"&_O1@H1^5>A[:#7*
MXZ'9+,:$G:4-/D8FF?$#P]Y8C*36//1X]P)^JYS]373V6LZ9J*YM+^WFSV20
M$BN4O/AAIDN3:7=Q;D_WL./Z5S]Y\,M6A.^UN+:XP<J-Q1OUXJ5"C:T78Q=+
M!U=8S:?G_7ZGK/OV]:*\;\GQIH&2O]H(B]P?-3'XYK=\,^/;Z?5HK#61&J2_
M(DH0H0W;/UH=!VNG<SG@)J+E"2DO(]'I#0:*P.`*,T&DH`**":2@`HJ*XN8;
M9`TSA1G`[D_056Q=7G7=:PGL/]8W_P`3_.LY5$GRK5EQ@VKO1$D]ZD3^4BM+
M,?\`EG'U_'L!]:C^R2W/S7K@KU$$9P@^IZM_*K$%O%;(4AC"`\G'?ZGO^-5Y
M+W>YBM4\^0'!;.$0^Y_H*SDNM5_+^M_ZT+C_`'/O_K8AUW4%T?0+N[48,49$
M8`P`QX%>-:+I5QKVK1V<3`-(2[N>BKGDUZCXI"6?AJ]N;UQ<2LGEHK?<#'L!
M_6L+X8:<5AO-2<?>(ACR.PY/^'X5WX>;5)R:L>CAIJAAIU%OW.NL-#L-$TZ2
M&RA"GRR&D/+OQW/]*O6G_'G!_N"G3_\`'O+_`+C?R-,M/^/.#_<%<C_BW\CS
M92<HMR=W<CM/]==_]=O_`&5:2#_C^N_^`?RHM/\`77?_`%V_]E6B`_Z==?\`
M`/Y&LX[1]7^I4MY>B_0+C_C]L_\`>;_T$TEU_P`?%G_UU/\`Z"U+<?\`'[9_
M[S?^@FDNO^/BT_ZZG_T%J)?:]5^@E]GT?ZF7X@\+6.NP.2BQ7F#LG48.?]KU
M%>3VLUQH6NQNR[9[2;#KVX//X5[K7E7CVS&G^*(KU4!CN%63!&067`;],5Z.
M'EO#H>AEU=R;HSU36AZ>R07MM&S('C=0ZYX(SR/H?I4!6ZM>4)N81_"3B0?0
M]&J*!"UM'=Z>X$<JB3R6.4.?3^[_`"J>*[21_+D4Q3=3&_!/T]?PKSG9R][W
M9?U]_HSS[-72U7;^OT)(+F*X4F-\D<%2,,#[BI*AGMHIR&(*2`?+(APP_P`^
MAJ$S3VW%POFQ#_EK&O('^TO]15\\H?']_P#GV_K4GE4OA^XN$TF::DB2H'C<
M.IZ%3D4N:U335T9M6T89KF/&G_'E9?\`7RO\C739KF?&G_'E9?\`7RO\C3$7
M/!?_`!_Z]_U]G^;5UU<CX+_X_P#7O^OL_P`VKKJ3&%)110`4444`%%%)0`M)
M15&2_#.8K1//D'4@_*OU/]*F4XQW*C%RV+CNL:%W8*H&2Q/2J/VR:[^6R3Y.
MGGR#"_@.II4L#*XDO9//8'(0#]VOX=_QJ2>^BA<1(#+,1Q%&,G\>P_&L92DU
M>3Y5^/\`7XEQ23M%7?X!#91Q/YTA::;',DG./IV'X5"^HB68P62":4<EB?D7
M\>_X4OV2:[^:]?"'I!&<+_P(]Z=&BQZIL10JBW```Z?-4^]9**Y4W\_Z]2M'
M=R=W^!6>U8:A9O<RF=V9N"/D'RGH/ZU:O?\`6VG_`%W']:6Y/^GV7^\__H)I
M+W_6VG_78?R-+D48R2[K]!\SDXM]G^I;HHHKK.<**@N+N*V4>:WS-]U`,LWT
M%5]EW>Y\QC;0'^!3\[?4]OPK.55)V6K+4&U=Z(DGOTBD\F)6FG_YYQ]1]3T'
MXU5DTB/46634XH9"#E8U08'ONZDU:S::;`.%BCSC`ZL?YDU'F[O.FZT@/<_Z
MQO\`XG^=9-N_O.[[+]?^#]QI'17CHN_^7_`+89-QC#`LH&0#DBGDU!;VT-JF
MV%`H/)/4GZGO4U=$;V][<Q=KZ!032$T4Q!5>X-T=J6ZH,YS(Y^[^'<U8-)4R
MCS*UQIV=RO!9QPN926EF/663EOP]/PHN+N*W8(<O*?NQH,L:CD^USR-&G^CQ
M#@R'EF_W1V^IJ6"UAME/EK\S<LY.6/U-9)/X::LN_P#6_P`_Q-';>;N0?9[B
M[YNW\N/J(8VZ_P"\W]!5M$2-%CC140<!0,`4I-`Y./6M(4U'7KW(E-O3H>>?
M$_4<+9::A)/,S@=^PKK?#6G?V5X=LK0C#A`S_P"\W)KSM_\`BJ/B-@<P"8?3
M9'7K)P.`,#L!V%=53W8*!W8K]W1IT?FR.?\`X]Y/]QOY&F6G_'E!_N"GS_\`
M'O+_`+C?R-1VA_T.'_<%<G_+SY'%]CYC+7_77?\`UV_]E6B'_C^N_P#@'\C2
M6O\`KKO_`*[?^RK1!_Q_77_`/Y&LX[1]7^II+>7HOT"X_P"/VT_WF_\`031=
M?Z^T_P"NI_\`06HG_P"/VT_WF_\`03276?/M/^NI_P#06HEM+U7Z"C]GT?ZE
MG-<E\0K#[5X>%RHR]K('SWVG@_XUUG\ZAO+9;VRGMI!E94*$?6NJ$N628J%3
MV52,^QSG@'4#>>&UA9LR6KF/_@)Y7^M=+-#%<)Y<J!UZ\]17FG@*Y?3?$MQI
MDS$&56CP>!N4_P!:]-JJ\%S-=&;XV'LZ[<>NJ*FVYM?N$W,(_A/WP/KWJ:&Y
MBN%+1/DKP0>&'U%2$U!/;13$.<I*.DB'##_'\:YN24/@U7;_`"?]?(Y^:,OB
MW&26B[S+`Y@E/)*C*D^XJ6(RE/WRJ'!(.TY!J.)KE'$<RAQVE7C/U%39IPC&
M_,E;R_K]!3;M9ZBYKFO&?_'E9?\`7RO\JZ2N:\9_\>5E_P!?*_RK5&9=\&?\
M?^O?]??]6KK:Y'P9_P`?^O?]?7]6KKJ3&%%%%`!1FC-07%U#:H'FD"CMZGZ#
MO2E)15V-)MV1-GFJMQ?16[",;I)B.(D&2?\``?6H<W=[TW6D!_[^-_1?YU/'
M#;6,3$!8UZN['D_4FLG.4OAT7=_Y?YE\JCOJ^W]?H0?9KB\YNW\N(_\`+"-N
MO^\W?Z5-)-;6$"@E8TZ*JCD_0=ZA^U7%WQ9ILB_Y[R+U_P!U>_U-2V]E%`QD
M):68]97.2?\`#Z"HCKK3U\W_`%_DBI=I_<OZ_P""18O+SKNM8/0?ZQO_`(FK
M-O;0VR;(4"@\GW^M345K&FD[O5]R)3;5EH@JI_S%F_Z]Q_Z%5JJH/_$W/_7`
M?^A45.GJ$.OH)<_\?]E_O/\`^@FB]_UMI_UW']:2Y(%]9$G`#.<GTVFH+B=[
MV2(6*B0QR!C*W$8_Q_#\ZQG))276_P"B-8Q;Y7TM_F:$LT<$9DE=40=6)P*J
M>?=7G%NOD1'_`);2+\Q_W5_J?RIT5B@D$UPYGF'1F'"_[HZ"B:^42&"!3/..
M"BG`7_>/0?SJI2;5YNR[=?Z]"(I7M%7?X?UZCX;6"T#29RY&7ED;YC^-0F\E
MNCML4!3H9W'RCZ#O0MDT["2]<2G.1$O"+_C^-7<```<`=`*(QDU9>ZOQ_P"!
M^8-I.[U?X?U^!6@LHX9/.=FFG(YDDY(^GH/I5G-!)HK:,5%61G*3D[L*0F@F
MBJ$%&:#24`%!-!I*`"D-%%`!67XAU`:7H%[=Y^98RJ#IECP*U*\\^)>K(8[?
M28GR^[SI@.P_A']:NG'FDD=&%I>UK1B,^&6GEI+W4Y!DC$*$^_+&O0I)$B0R
M2,J*.K,<`5R7@::8>%8(K>TPWF.3(Y(0\]?4GV%=)'9*7$MRQGE'0L/E7Z#H
M*BM5E*HU%?Y?\'Y&V,?-7DYLBFN9[F"06T>R/:?WLHQGC^%>OXFK-H?]#A]=
M@J.[N41#",O,ZD"-!ECG^0]S6=;:NZQ00BS8L54#]X!G.X#_`-!-<JDHU+MM
MZ=%?\MC+DE.'NJW]>9HVG^NN_P#KM_[*M)!_Q_7?_`/Y5FVVJN!+,+1BLK1R
M+^\`P'VJOZT0ZJYO)"+-B92@`\P<?>'_`+(U)3TCH]&^C\_(IT9^]Z=UY>9I
M3G_3;3_>;_T$UES-=6NK0VQ<M%/*9()).0IP=R'^8_&A]7:6YMF%HPP"X!D'
M(*O_`/$-4.H7)U18+<V\L3%A(CHX+`[&92.GIFFY)\R:>K71^7D'LIJSTT3Z
MKS\S:6Z"L$G3RG/`).58^Q_H:GZ>U4-,O5U*R(F4>=&?+G0C`#?3T/6I?)E@
M'^CMN0?\LI#P/H>U:IRCYK^OZ_0YVHO39GF_BV)M#\:1:C$,+(RS@^XP&KTZ
M.5)X4FC.4D4,#['FN`^(\HFAT\>24968,6&&''3TQWR*VO`^K)J&@QVQ?-Q:
M#8RGJ5[&NR3YZ49H[\3"4\-"HUJM#IR:3-!II-8GF"DTE%%`!7->,_\`CRLO
M^OE?Y5TM<UXS_P"/*R_Z^5_E0@+G@S_C_P!>_P"OK^K5UU<CX,_X_P#7O^OK
M^K5UU)C"F22)$A>1@J@9+$]*?FLSR$N-5F$PWK$D916.0"=V3CIGCK6=23C9
M+=E1BG>_0?\`:9[OBS3;&?\`EO(.#_NKU/U.!4D%C%`YE8M+,1S*YR?P]!2S
MWL<+"(!I9B.(D&2?\![FHOLT]V,WC;(S_P`L(VX_X$W?Z<"LM.;^:7X+^OFS
M3IV7XO\`KY(5[[>[16:>?(."P.$4^[?T%"6.]Q+=OY\@.0N,(I]E_J<U;1%C
M0)&H55&``.!3JT5-O6;O^1'/;2.GYA_2BBBM2`I***`"L:_U.#3M43S,F26+
M9&@ZL=U;-8>L7-A;W1&H1":-X=HB\O?N.?3^IXK&M>RL[:[FU!)RLU<<6@NG
M62_=I-N2L2P/L7],M^/Y59?6=/A=(/-(E8?)$(V#-]!BL%(K\QN;35HM/@(^
M2UEG$S#_`(&<E..,#=CM3[:ZL87AM%M#!=RW$99P_G>;ALD^;R3_`,"P?:LV
ME3BY1DF_Q_,Z724M[_Y?A^5_4W"ES=*3.QMH`/\`5HWSD?[3#I]!^=5X-:T:
M*$+!,%C[!(7Q_*M2?_CWE_W&_E678745CX5@NYO]7#;[VQUP*WC32=]WW.*4
MV].A+_;^F=?M#?\`?I_\*FM-4L[Z5X[:;>Z`,RE"I`/U`K*BD\1W5JE]&;*/
M>H9+1T).T^K^M6X"Q\22%U"L;%"P!R`=YJR35I,T9HH`*#0:2@`H-)10`4E%
M&:`"BDI"`00>0>*`.<\3^*X-#M"L`$UXY*HN,HI]STX]*\AGGGO+IYI6:6>5
MLEB>I->UZ[HEKJVB26;JD04%HG`P(V'>N4\/^"HX62XGV7,RG(<Y$*$>G=S^
M0K6G7A2A[WQ=D>S@JU"E2<NIV&GQ0Z-HEG;R.$2*)5YSR<?J:>6NKKA0;:$]
MR/WA_HO\_I4L5HD;^:[-+,>LC\D?3T_"IZYFIS=Y:+M_P?\`(\N4U=M:OO\`
MU^I';V\5L-L2;<GDGJ?J>]<]:_\`'U:?[L/_`*%-73#[P^M<Q:_\?-I_NP_^
MA35M3BHQLBJ;;4FPM3_Q+XO]RQ_]#6BV/^G1?[Z?^ASTEJ?^)?%_N6/_`*&M
M%M_Q_1?[Z?\`H<]:/J;O:1'%_KK;_KBG_HNXJS:?\A&R^D?_`*(DJK%_KK;_
M`*XI_P"B[BK-K_R$;+Z1_P#HB2AA/KZ$^K6[6]Q'JL)=3&-MP(SRT?K[D=>:
MO+<LB!I</$R@B:,94CW';_/2K!P1@\@CD5E61.FWITU_]1)E[5CT`_B3\.HK
MG<-;IV9QJ6EFM"AXWM%OO"TTB88P$3*P.>!U_2O,=,U.YTF_CN[9L2+P0>C#
MN#[&O9YK-'1Q'M59`0\9&4?ZC^HKBK_P+;R7T9MI/LB,X$D4AW+C_8;^AK>C
M7C%<E33\CU<#B*4:;ISV.OT?5X-:TY+N`,H.0Z-U5JOU!;65M:111P1*B1*%
M3`P0*GK/JSRJCBY-PV"BBB@@*YKQG_QY67_7RO\`*NEKFO&?_'E9?]?*_P`J
M$!<\&?\`'_KW_7U_5JZ[-<CX,_X_M>_Z^OZM76TF,*SI+.YDOII$G$44B(&*
MCYSC/X#KUK1HQ43@IVOT*C)QV((+6&U3;#&%!.2>Y^I[U.:,TE4DDK(3;;NP
MHHHIB"DHHH`****`"J956U8@J#^X'49_BJY5,?\`(6/_`%P'_H595.GJ7#KZ
M%DQI_<7\JJ:@BK'`0H!^TQ<@?[0J[5/4/]5!_P!?$7_H0HK)>S8Z;]]%F<_Z
M/+_N-_(UE65I'J'A2&TE)$<]ML8CJ,UK,H92IZ,"#]*RHM&EMX5AAU>^2-!A
M5`C.!_WS6IF5(&\1VMJEBMG:RO&`B79FPI`[E.N<=A5R+=_PDLF\J7^PINQT
M)WFG_P!F7/\`T&K_`/*/_P")I]GIOV6[DNGNY[F5XQ'F7;P`2>P%`%ZBBDH`
M*2BB@`I**,T`!I**2@!3244AH`CFABG4+*@<9!P:?_(<4M)2LKW'=[!1124Q
M"C[P^M<S:_\`'U:?2'_T*:NE!^8?6N:M?^/JT^D/_H4U7#9FU+:0EK_R#XO]
MRQ_]#6BV_P"/Z+_?3_T.>DM#_H$7^Y8_^AK1;?\`']%_OI_Z'/5]&=#VE_70
MBB/[ZV_ZXI_Z+N*LVG_(2LOI'_Z(DJM%_KK;_KBG_HNXJS:_\A&R_P"V?_HB
M2AA/KZ&]534+07MJ8PVR52&BD'5''0U:S25D<!5T^]-Y;YD79<1L8YD_NL/Z
M'J*LLBNI5E!4\$$9!K,OP=/NEU.-28R`ETH[IV;ZC^5:8(90RD%2`01R#0`*
MH50H&`.`/:EHHH`****`"N:\9_\`'E9?]?*_RKI:YKQG_P`>5E_U\K_*A`7/
M!G_']KW_`%]?U:NMKDO!G_']KW_7U_5JZVDQA2444`%%%!H`*2BB@`HHHH`*
M**0T`!JH/^0L?^O<?^A5;JH/^0LW_7`?^A5G4Z>I<.OH6R:IZA_JH?\`KYB_
M]"%6ZJ:A_JH/^OF+_P!"%*M_#84OC1;I***U("BBDS0`4E%!-`!244$T`!-)
M124`%&:,TE`!1124`%&:":3-`!2&BDH`4?>'UKFK7_CYM/\`=A_]"EKI`?F'
MUKFK8_Z3:?[L/_H4M7#J;4MI"6O_`!X1?[EE_P"AK2VW_']%_OI_Z'/3;4_Z
M#%_N67_H:TMM_P`?T?\`O)_Z'/5OJ=#^U_70BB_UUM_UQ3_T7<59M3_Q,;/Z
M1_\`HF2JL7^MMO\`KBG_`*+N*LVO_(1L_I'_`.B9*&$^OH;U%%%9'`!`92&`
M((((/(-4--AFLGELF5FMD^:"0\X4_P`!]Q_*K]9$-J;V^OC)=W:".;8BQR[5
M`P*`->EYKEY;_28;F6&2_P!74QMM=]Q*`_[V*N7EJ+6VAN;>^O'S+&`6FW*5
M)%`&W10>IHH`*YKQG_QY67_7RO\`*NEKFO&?_'E9?]?*_P`J$!<\&?\`']KW
M_7U_5JZRN3\&_P#']KO_`%]_U:NLI#"BBDS0`9HHHH`****`"BBDH`***,T`
M&:JA3_:A?!V^2!GWS5FD)J91O8:=@S56^4M'"`"<7$9..<`,*M4=*)QYHM#C
M+E=PI**,U1(&DHI":`#-%%)0`N:2@TE`!2$T4$T`%)110`4$TF:3-`"YI#0:
M0T`!/-)FBD)H`4'YA]:YJV!^TVG'\,/_`*%+729P<CJ*SAHU@""(>1C^(]L_
MXT.4E\*O\[?HS6E.*34F9EJ#]@B_W++_`-#6DM@?ML7'.Y/_`$.>M,:+8*H`
M@X&T?>/:D&BV`8,(3D8/+'W_`,:7M*O\J^]__(F[JTM5=Z^7_!,B('SK;_KB
MG_HNXJS:C&HV>?\`IG_Z)DJ\-$T\$'R#P,??/O\`XU+!IEI;S++%&5=1@'=G
ML1_6A5*C>L5]_P#P!3JTVG9O;M_P2W10!15'&%4--_X_-2_Z^?Z"K]9,4MS9
M7M]_Q+[B5)9MZ/&4P1@>I!H`R[;5=/LO[<ANYT#/<-B(\E\CL*L112V_A6PC
MF4JXEC.T]5&[@5=^TGS#)_8=SO)SNQ'G/_?51WL]U>Q10KIETA\Y&+.4P`"/
M]J@#:/4_6DH)R310`5S7C/\`X\K+_KY7^5=+7->,_P#CRLO^OE?Y4("YX,_X
M_P#7?^OL_P`VKK*\^T%=;;4]:_LJ:Q1/M1W_`&E6)/+=,5N^5XQ_Y^='_P"_
M;U7+YFRI75^9'1YHKG/*\8_\_.C_`/?MZ/*\8_\`/SH__?MZ.3S0_8_WD='1
M7.>5XQ_Y^M'_`._<E'D^,/\`GZT?_OV]'+YH/8_WD='17.>5XP_Y^='_`._;
MTGE>,/\`GYT?_OV]'+YH7L?[R.CHKG/*\8?\_.C_`/?MZ/*\8?\`/SH__?MZ
M.7S0>Q_O(Z(FBN=\GQ?_`,_.C_\`?MZ/*\7_`//SI'_?MZ.7S'['^\CH:*YW
MRO%__/UI'_?MZ#%XP_Y^=(_[]O1R^:#V/]Y'19I*YWRO&'_/SI'_`'[>CRO&
M'_/UI'_?MZ.3S#V*_F1T1I*YWRO&'_/SI'_?MZ3RO%__`#]:1_W[>CD\P]BO
MYD=$:*YWRO%W_/SI'_?MZ/)\7?\`/SI'_?MZ.3S#V/\`>1T5(:YXQ>+O^?G2
M/^_;TGE>+O\`GZTC_OV]'+YA[%?S(Z&DKGO*\7?\_.D?]^WH,7BW_GYTC_OV
M]')YA[%?S(Z&BN>\KQ;_`,_6D_\`?MZ/*\6_\_6D_P#?MZ.3S#V/]Y'04$US
MWE>+?^?G2?\`OV])Y?BW_GYTG_OV]'+YH/8_WD=!17/F+Q;_`,_.D_\`?MZ3
MRO%G_/SI/_?MZ.3S#V/]Y'04AK`\KQ9_S\Z5_P!^WI/*\5_\_.E?]^WHY/,/
M8_WD;Y-&:Y_RO%?_`#\:5_W[>D\KQ7_S\Z5_W[>CE\P]C_>1T&::36"8O%?_
M`#\Z5_W[>CRO%7_/SI7_`'P]'+YA['^\C>HK!\KQ5_S\Z5_WP])Y7BK_`)^=
M*_[X>CE\P]C_`'D;]%8'E>*O^?G2O^^'H\KQ5_S\Z5_WP]'+YA['^\C?HK`\
MKQ5_S\Z5_P!\/1Y7BK_GYTK_`+X>CE\P]C_>1OT5@>5XJ_Y^=*_[X>CRO%7_
M`#\Z5_WP]'+YA['^\C?HK`\KQ5_S\Z5_WP]'E>*O^?G2O^^'HY?,/8_WD;]%
M8'E>*O\`GYTK_OAZ/*\5?\_.E?\`?#T<OF'L?[R-^N:\9_\`'E9?]?*_RJ;R
MO%7_`#\Z5_WP]8OB--;6&T.H36+Q_:%P(%8'//K1R^8O8_WD;_@W_C^UW_KZ
M/\VKK*Y/P;_Q_:[_`-?9_F]=94&053:]?SI(XK2:7RR`S*R`9P/5@:N5C7<\
M\-MJ9M8VDN'D6.-1ZD`9_P#KT`6Y+^:*,R/87`11EF\R/@?]]5:>>)-H=U4M
MR`3@FL"P6XMM$O;"XADC\A<Q>8P8LA]QP3G/YUKM`99%^9E3R=I(QS[5$VTO
M='%)O4M!@V<$'!P<'H:7/%4=DT32!$8JVX+@]/?\N]+Y$A?+/(<R$'Y^-M9J
MK+^4IP7<M[@6(!Y';TI'=4!+,`!U).*S_*F!?*R[MH",&X!]_P#Z]6958212
M;-^P<@=03CD4*K)INPW!)[DZNKJ"C!@>A'(HW#<5R,@`D>U5RSJZR+`P7Y@5
M&,GI@TEO"Z2[Y,EO*12=W4C/_P!:J51MI)"Y4DV6LTE%!-:D%1[U_.DCBM)I
M?+(#,K(`._=A3&O9D0R&PG"@$DB2,_\`LU,()_M0`9)(``_W!6/X<2:+1+M)
M$8($0J2A09V#<,'T(Y/?-`'1^<GD+*6"HP!R3CK3U974%2"#R".0:J['>PMA
M&<,!&<]<=*B:&<!0I<#!/`R=WKU%8SJ2C*RC=&D81:O<O,P522<`=SP*4U2>
M*1Q,C!V#;3DMC)R*!%(BIN$K`@D@-R#_`(8H]K*_PCY%;<MAE+%006'4=Q1D
M;L9&0,D=P*I1Q3.8Q*9`N!N^;&:?!$XE$D@;=Y84DGOFB-63:]T3@E?4LE@"
M`3C)P,\9-!JF8I'<95SMDW`EL=C_`/6IKQRK#@B5CY?RD-R&YZTO;2U?*/V:
M[E[^5)FJ2"5I&QYFX.`&W?*.F?ZU<SZ=*N$^;H1*/*!JM-=-'.(8[>25BI8[
M2H`'`_B(JR36=="9KJ<0$"8VC",G^]D5H22_:Y^?]`GXZCS(\_\`H52PS+/`
MLP!`8$X/45E:4EFLD8AM+J.Y6,B5I%<#..=Q/#'-7[+)TR,#J588_$T/8181
MUD7<C!AZ@YIQ_2J"Q3"+`W@';NR/F.![8XIY2;8`WF-\IVX."#[USQKR:UB;
M.DKZ,M&D-0PI(J.6)WD8&3D5$4E*D*)%)`#$MDDY'3]:MU7:_*3R)NURV2`1
MDXR<<]Z*K/$QP!GY9"4)8\#!_K3H5</G#@;?FW'.3[4*I)NS0."M>Y/1116Q
MF5GNV$LD<=M++Y>`6#*!D\]R*8][+'&TC6,P1022'C.!_P!]5!<AFMM6502Q
M0@`=2=@JC9HJP79MHI8K8VJAPX(!D]@?;KCVH`WRZA`Y8!<`Y)Q2@AE!!R#R
M".]0N&:U4#.0%/'7M4)BF"J`7"C.`!DY]^16$ZLHRM:YK&"DKWL7:*JNDO((
M<OQAE.!CBI`D@MV`)\PY/)YZ_P"%-56VU87(DMR;%)D;L9YQG'>JPC=F``D6
M/(X+<XH\J7[PW;@A&<^_^%+VLOY1^S7<M45%"&!;A@AQ@,<FI:UB^97,VK.P
M5S7C/_CRLO\`KY7^5=+7->,_^/*R_P"OE?Y50BWX-_X_M=_Z^S_-JZRN3\&_
M\?VN_P#7V?YM764AA5-[)O/DDCNIHO,()5<$5<S24`49+"26(QR7UP588(P!
MD?E4[L_FB&,JN%R6(SC\*GS44D*2D%LAAT(."!4S3:T'&U]2(76TLLP&5)&X
M=#C^M-.H1"0IAA@X)]#4WV>+RQ&4!4'<`>>:#;QERQ!YR2`<`UERU;:,N\.Q
M!]K;?DQ,$,8<CN.?\\5(;D!AA&*[MF\>M/,*$$$=5"]>U,-M$7#$'(.[`.!G
MUHY:JZA>'88MZKH&,;J"`5!_BSQ4D4QD9P49&4@$$YI)+9&B"#C``4]<"D@@
M\D.2VYF8$FB/M5))[`^2S:)J**2MS,JM9,9Y)8[F6(R$%E7!&1Q3'LI75D:_
MN"&&","KII*`(B5MXD0*6P`J@=Z;]J0`[@5(R#GU&.*D>-95VL#P<Y':F^1'
MM5=F=IW`GDYK.2J7]TM<MM2'[=%O*E6XR,^XJ3S_`-TDA1LO@*O<FCRHC(1S
MD@DKGCFE*1RQ`#E1TQQC%3'VFMV-\G1$8NMS!!"Y8DC;TQBFO?Q*1PV0,GL1
M0+:(L-I(V%B<'G)Q4GV>/C"D``#`.,_6IM6?5#_=H%E5Y#&`05&3GH!V_.HU
MN'+%3&2VY@`#U`Q4PB56W!<$YY]:8T"-V(().0<8JW&I;<E.`Y'5T#*.#SSP
M<TXFF`+$@`^51@#TIV:T5[:[DOR#-5IK4R3B99Y(F"E3MP01^-6*0U1)5-K,
M1@WT^/H*>D8MK01HQ(C!P3R3UJ<TQP&4@]"#FE+;0:W(A<X50Z,&*@J.N::9
MVW(H0@E@'4GD41QPLI"?,"`,YR0*D6)4Q@$D'.3US6$55:W-&X+H1)<LT0+1
MDD`EL=A2FX&_`1B-VT$=S3S;QD`;2`!C@XS3O*7CC^+=34:J5FP<J>]@1PZ9
MP002"#VIU(JA0<#&22?J:6MHWMKN9NU]`HHHIB*K6A\^22.YEC+X)"X(XXIL
MED\J,CWLY5A@C`JY10`PD1(,]!@9]!4;W2(0"I)YQCVJ8@,I##((QBF-%&`H
M.5`PH(.*RJ*?V6:0Y?M$;7#$`QH2-X7)P!3DF+@81GQP6`P!3_*7&`.-V['O
M2>0@((!&.H!(!J>2K>]QWA:UAC7'RDA#@@[6/?&:<92!&`A=G&<#@=J#;QDY
M(/<XSP*5X0[1DD@*"!C@]J+5=;A>`S[0NTD(Q`&7/3`H><[6,:$E6`YXSR!3
MS!$0!M(`&.#UH\F/<QQRV._I1RUGI?\`K^K!>FN@L4@D!8`C!Q@]:YWQG_QY
M67_7RO\`*NC2-4)(ZL<G)R2:YSQG_P`>5E_U\K_*MH7M[VY$K7T+?@W_`(_M
M=_Z^S_-JZPFN2\'?\?\`KO\`U]'^;UUE`@H)H)I*`"BBDH`***2@`HHS24`%
M!-!I*`"@FC-)0`4AHI*`(YT,C1@=`<GG%54@G&_>SY((8C`S5N1_+`PI9F(`
M&<9-0BX=IHU"8&]E8%L]!7/4C3<M=_Z1M!R4="/[.S.C,F"0H;#=@:/*D!^=
M&<?PX?&VI'NU68QA7(!`+`9Q0;H_*1$2K$A2#UQFHY:2>C_K[OZ8[U.P+%L\
M_"D%SP0>3Q5?8Y<!HV)$?`#X"G)YJ9[Q!@JI8G`&/\GI2I<AV4!"-PSD\8/I
M3:I2:2?],$YI7:(6@F*$EB26RV.<B@Q2[`&5I/E(`W8P>?\`ZU7<TF:OZO'N
M3[5E%H92H!0LV5PV[`'3-7:0F@FM*=-0O8B4W(,TAH)I*T(`TR0;XV7&<@C%
M.IKL$1F(R`,X'6E*UG<:O?0K+"R[08RR!0-H;!SBA()-BEMVY5``W9P<_P"%
M2FX*J6\HD+C<0W3-,$\JG+@;=[`\]`*X[4EW.B\V1DLTR@9\T.<L#QCGM4EO
M$Z,6<MC'.>A-"W6[&(FW$@#MG.:LU5*G"3YD[V)J3DERM6*C12G<`"'.[+[N
M#P:M(H55`[#ZTM%;PIJ#NC.4W)6"BBBM"`HHHH`CF#-'A>3D9P<$CO4(@+<%
M"%$BLH+9P*M45E.DI.[+C4<59%:='9FPA;*@(0V,4Q4<LQ"G<'P'+<#I5RBI
M=!.5[E*JTK%-(IE9BQ8D@@]@?3\JLPAECP_+`G)ZYI]%5"DH;,4JCEN%%%%:
MF85S7C/_`(\K+_KY7^5=+7->,_\`CRLO^OE?Y4("UX._X_\`7?\`KZ/\WKK,
MUY>FIZQHVJ:D+*V8I-<,26A+`X)_QJ?_`(2[Q+_S[_\`DN:+#/2**\W_`.$N
M\2_\^_\`Y+FC_A+O$O\`S[_^2YHL!Z/17G'_``EOB7_GV_\`)<TG_"6^)?\`
MGW_\ES18#T>@UYQ_PEOB7_GW_P#)<T?\)9XD_P"?;_R7-%@/1J3->=?\)9XD
M_P"?;_R7-'_"6>)/^?;_`,ES18#T6C->=?\`"6>)/^?;_P`ES1_PE?B3_GV_
M\ES18#T2DKSO_A*_$?\`S[?^2YH_X2OQ'_S[?^2YHL!Z&317GG_"5^(_^?;_
M`,ES1_PE7B/_`)]O_)<T6`]`=%D7##(ZCVI$ACCQM3')/YUP'_"5>(_^?;_R
M7-'_``E7B/\`Y]O_`"7-2X)N]A\SM8[YHD9]Y7YN.:001+()`GS`D@]A7`_\
M)3XC_P"?;_R7-'_"4^(_^?;_`,ES1[./8.9G>F&,KMV@#)(QQ@T"&,,I"`%1
M@>U<%_PE/B+_`)]O_)<TG_"4>(_^?;_R7-'LX]@YF>@$TF:X#_A*/$7_`#[?
M^2YI/^$G\1?\^W_DN:JQ)Z`329K@?^$F\1?\^W_DN:3_`(2;Q%_S['_P'-`'
M?4E<%_PDWB+_`)]C_P"`YH_X2;Q%_P`^Q_\``<T`=[2$!E((R#QBN#_X2;Q%
M_P`^Q_\``<T?\)-XB_Y]C_X#FBP'<O!&YRR9/&?>G;%_NYY)Y]:X3_A)O$7_
M`#['_P`!S1_PDWB+_GV/_@.:GDCO8?,^YW(AC7!"\@@COBI*X+_A)O$7_/L?
M_`<T?\)-XB_Y]C_X#FFHI;`VWN=[17!?\)-XB_Y]C_X#FC_A)O$7_/L?_`<T
MQ'>T5P7_``DWB+_GV/\`X#FC_A)O$7_/L?\`P'-`'>T5P7_"3>(O^?8_^`YH
M_P"$F\1?\^Q_\!S0!WM%<%_PDWB+_GV/_@.:/^$F\1?\^Q_\!S0!WM%<%_PD
MWB+_`)]C_P"`YH_X2;Q%_P`^Q_\``<T`=[17!?\`"3>(O^?8_P#@.:/^$F\1
M?\^Q_P#`<T`=[17!?\)-XB_Y]C_X#FC_`(2;Q%_S['_P'-`'>US7C/\`X\K+
G_KY7^58__"3>(O\`GV/_`(#FJMYJ.L:L8(KJV?8D@8;82.:8'__9
`


#End
