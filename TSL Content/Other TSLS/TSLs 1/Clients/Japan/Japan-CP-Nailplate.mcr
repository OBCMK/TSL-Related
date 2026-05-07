#Version 8
#BeginDescription
Version 1.0   th@hsbCAD.de   17.05.2008
   - inserts a CP-L or CP-T nailplate as T-Connection between two beams
   - supports TSL hsbBOM
   - the symbol display is only visible if the display 'Japanese Symbols' or 'hsb:Layout' is added to the object 'hsbCAD Tsl T-instance'
     in the selected configuration
   - 'japanes symbol will display the text in ISO direction, while 'hsbLayout' will display these texts in alignment with the element
How to use:

1) automatic insertion
   - select opening(s), multiple selection with different styles is supported
   - the type will be set to CP-L on openings with sill height = 0,
     CP-T will be used for any opening with sill height > 0

2) manual insertion
   - select male beam
   - select female beam

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};
	String sArType[] = {"CP-T", "CP-L"};
	PropString sType(1, sArType, T("|Type|"));	
	PropString sMillIn(2, sArNY, T("|Housed Connection|"));	
	PropInt nColor(0, 171, T("|Color|"));
	PropString sDimStyle(0, _DimStyles, T("Dimstyle"));	
	
	double dLength = U(200);
	double dWidth = U(150);
	double dThickness = U(2.3);
	double dWidth2 = U(25);	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();	
		
		PrEntity ssE(T("|Select opening(s) or the male beam|"), OpeningSF());
		ssE.addAllowedClass(Beam());
		Entity ents[0];
		
		Beam bm;
		OpeningSF op[0];
		if (ssE.go())
		{
			ents = ssE.set();
			for (int i = 0; i < ents.length(); i++)
			{
				if (ents[i].bIsKindOf(Beam()))
					bm = (Beam)ents[i];
				else if (ents[i].bIsKindOf(OpeningSF()))
					op.append((OpeningSF)ents[i]);				
			}
		}
		if (op.length()<1 && bm.bIsValid())
		{
			_Beam.append(bm);
			_Beam.append(getBeam());
		}
		else if (op.length()>0)
		{
			for (int o = 0; o < op.length(); o++)
			{
				Element el = op[o].element();
				PlaneProfile ppShape(op[o].plShape());
				ppShape.shrink(-U(10));
				PLine plShape[] = ppShape.allRings();
				Body bdInt;
				if (plShape.length()>0)
				{
					bdInt = Body (plShape[0], el.vecZ()*U(1000),0);	
				}
				// get element from opening
				
				// filter beams of opening
				Beam bm[] = el.beam();
				Beam bmMale[0];
				Beam bmFemaleAll[0];
				for (int i = 0; i < bm.length(); i++)
				{
					if (bm[i].type() == 56 && bdInt.hasIntersection(bm[i].envelopeBody()))// supporting beam
						bmMale.append(bm[i]);
					if 	(bm[i].type() == 25) // bottom plate
						bmFemaleAll.append(bm[i]);		
				}
	
				
				// declare the tsl props
				TslInst tslNew;
				Vector3d vUcsX = _XW;
				Vector3d vUcsY = _YW;
				Beam bmAr[2];
				Entity entAr[0];
				Point3d ptAr[0];
				int nArProps[0];
				double dArProps[0];
				String sArProps[0];
				Map mapTsl;	
				
				entAr.append(op[o]);
				sArProps.append(sDimStyle);
				
				if (op[o].sillHeight() <=0)
					sArProps.append(sArType[1]);	
				else				
					sArProps.append(sArType[0]);	
				sArProps.append(sMillIn);			
				
				nArProps.append(nColor);					
			
				entAr.append(op[o]);
				// try to find male/female couples
				for (int i = 0; i < bmMale.length(); i++)			
				{
					Beam bmFemale[] = bmMale[i].filterBeamsTConnection(bmFemaleAll, U(5), true); 
					for (int f = 0; f < bmFemale.length(); f++)
					{
					// check if beams have already this tsl attached
						Entity entET0[] =  bmMale[i].eToolsConnected();
						Entity entET1[] = bmFemale[f].eToolsConnected();
						int bErase;
						for (int i=0; i<entET0.length();i++)
							if (entET1.find(entET0[i])>-1)
							{
								if (entET0[i].bIsKindOf(TslInst()))
								{
									TslInst tsl = (TslInst)entET0[i];
									if (tsl.scriptName() == scriptName())
										bErase=TRUE;
								}
							}
						
						if (!bErase)
						{
							bmAr[0] = bmMale[i];
							bmAr[1] = bmFemale[f];
			
							// create tsl
							tslNew.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr, 
					      		nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
						}
					}	
				}// next i male beam
			}// next o opening
			// erase the caller instance
			eraseInstance();
		}// end if op[o].length>0		
		
		
		// check if beams have already this tsl attached
		Entity entET0[] = _Beam[0].eToolsConnected();
		Entity entET1[] = _Beam[1].eToolsConnected();
		int bErase;
		for (int i=0; i<entET0.length();i++)
			if (entET1.find(entET0[i])>-1)
			{
				reportNotice("\n" + entET0[i].typeDxfName());
				if (entET0[i].bIsKindOf(TslInst()))
				{
					TslInst tsl = (TslInst)entET0[i];
					if (tsl.scriptName() == scriptName())
						bErase=TRUE;
				}
			}
		if (bErase)
			eraseInstance();		
		
		
		return;
	}	
//end on insert________________________________________________________________________________

// standards
	Vector3d vx,vy,vz;
	vx = _X0;
	vy = _Y0;
	vz = _Z0;

	Beam bm0,bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];

// add triggers
	String sTrigger[] = {T("|Swap Direction|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// direction
	int nDir = 1;	
	if (_Map.hasInt("Direction"))
		nDir = _Map.getInt("Direction");
	
// trigger0: swap direction
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		nDir *=-1;
		_Map.setInt("Direction", nDir);
	}	
			
// ints
	int nType = sArType.find(sType);
	int nMillIn = sArNY.find(sMillIn);
		
// check if opening is attached
	OpeningSF op;
	for (int i = 0; i < _Entity.length(); i++)	
	{	
		Entity ent = _Entity[i];
		if (ent.bIsKindOf(OpeningSF()))
			op  = (OpeningSF)ent;				
	}
	
// in case opening, autoalign the connector
	if (op.bIsValid())
	{
		Point3d ptOp[] = op.plShape().vertexPoints(TRUE);
		Point3d ptMid;
		ptMid.setToAverage(ptOp);	
		ptMid = Line (_Pt0, bm1.vecX()).closestPointTo(ptMid);
		ptMid.vis(3);
		vy = _Pt0 - ptMid;
		vy.normalize();
		vz = op.element().vecZ();
	}
	else
	{
		if (vz.isParallelTo(bm1.vecX()))
		{
			Vector3d vtemp = vz;
			vz = vy;
			vy = vtemp;
		}	
		
	}	

// swap side
	vz *= nDir;

// refernce point
	Point3d ptRef = _Pt0 + vx *.5*(bm1.dD(vx)+dWidth2) - vy * .5*dWidth2 + .5 * vz * bm1.dD(vz);
	if (nMillIn)
		ptRef.transformBy(-vz * dThickness);
	
	ptRef.vis(6);

// metalpart
	Body bd(ptRef, vx, vy,vz, dLength, dWidth2, dThickness, -1, 1, 1);
	if (nType == 0)
		ptRef.transformBy(-vy*.5*(dWidth-dWidth2));
	bd.addPart(Body(ptRef, vy, vx,vz, dWidth, dWidth2, dThickness, 1, -1, 1));
	bd.vis(256);
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);		
	
// toolings
	if (nMillIn)
	{
		Point3d ptBc = _Pt0 + vz * (.5 * bm1.dD(vz)-dThickness);
		BeamCut bc(ptBc , vx, vy,vz, dLength - vx.dotProduct(ptRef-_Pt0), bm0.dD(vy)*2, dThickness*2, -1, 0, 1);	
		bm0.addTool(bc);
		BeamCut bc2(ptRef , vx, vy,vz, bm1.dD(vx)*2, dWidth, dThickness*2, 0, 1, 1);	
		bm1.addTool(bc2);		
	}		

// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
//	dp.addHideDirection(-vx);
//	dp.addHideDirection(vx);
	dp.draw(bd);	
	
// plan display
	Display dpPlan(nColor);
	dpPlan.dimStyle(sDimStyle);
	dpPlan.showInDispRep("Japanese Symbols");	
	//dpPlan.addViewDirection(-vx);
	double dSize= dpPlan.textHeightForStyle("O", sDimStyle);	
	if (_PtG.length()<1)
		_PtG.append(_Pt0 + vz * (.6*bm0.dD(vz) + .5 * dSize));

// build read direction vectors
	Vector3d vxRead, vyRead;
	vxRead = vy;
	if (vxRead.isParallelTo(_YW) && !vxRead.isCodirectionalTo(_YW))
		vxRead = _YW;
	else if (vxRead.isParallelTo(_XW) && !vxRead.isCodirectionalTo(_XW))
		vxRead = _XW;
	else if (vxRead.dotProduct(_XW)<0)
		vxRead *=-1;
	vxRead.vis(_Pt0,1);	
	vyRead = vxRead.crossProduct(-_ZW);		
	
// text orientation
	int nFlip = 1;
	if (!vyRead.isCodirectionalTo(vz) && vz.dotProduct(_Pt0-_PtG[0])<0)
		nFlip *=-1;	
		
// symbol definition
	PlaneProfile pp;
	PLine pl(vx);
	if (nType == 0)// CP-T
	{
		LineSeg ls(_PtG[0] - .5*vz*dSize - vy*.05*dSize,_PtG[0] + .5*vz*dSize + vy *.05*dSize);
		pl.createRectangle(ls, vz,vy);
		pp = PlaneProfile(pl);
		ls =LineSeg (_PtG[0] - .25*vy*dSize - vz*.05*dSize,_PtG[0] + .25*vy*dSize + vz *.05*dSize);
		ls.transformBy(-vz*.45*dSize);
		pl.createRectangle(ls, vz,vy);
		pp.unionWith(PlaneProfile(pl));
	}			
	else if (nType == 1)// CP-L
	{
		pl.createCircle(_PtG[0], vx, dSize/2) ;
		PlaneProfile pp0 (pl);
		pp0.shrink(.125*dSize);
		pp = PlaneProfile (pl);
		pp.subtractProfile(pp0);
		
	}
// draw symbol		
	dpPlan.draw(sType,_PtG[0], vxRead, vyRead, 0,nFlip*3);
	dpPlan.draw(pp,_kDrawFilled);	
	
// plan layout display
	if (op.bIsValid())
	{
		Display dpPlanLayout(nColor);
		dpPlanLayout.dimStyle(sDimStyle);
		dpPlanLayout.showInDispRep("hsbLayout");	
		dpPlanLayout.draw(sType,_PtG[0], op.element().vecX(), -op.element().vecZ(), 0,-nFlip*3);
		dpPlanLayout.draw(pp,_kDrawFilled);
	}
// bom
	Map mapBom;
	String sCompare;
	mapBom.setInt("Qty",1);

	mapBom.setDouble("Length",dLength);
	mapBom.setDouble("Width",dWidth);
	mapBom.setDouble("Height",dThickness);
	mapBom.setString("Name", sType);
	mapBom.setString("Quality","");
	sCompare = scriptName() + sType + String(dLength) + String (dThickness)+ String (dWidth);				
	_Map.setMap("TslBOM",mapBom);
					
// setCompare key
	setCompareKey(sCompare);		

#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`:P!K``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$``("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("
M`@("`@,#`@(#`@("`P0#`P,#!`0$`@,$!`0$!`,$!`,!`@("`@("`@("`@,"
M`@(#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#
M`P,#`P,#`__$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`2P!D`,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`-#YL?3Z#I7S&QO^AOZ$C3IK5H>EQHMXH0$!F9`C+@Y'>OD^
M+HI8'"5?^?6*IZ]$I1FG^A]7PA+_`&[%4ME4PT].[C*#7W'E$'[N6+)`*S*,
M],`,OZ]:\+#/DQ.'DGR\M2#O_P!O(^FQ$>;#8B-OBI35O^W6CN!L'<C].E?I
M/Z'Y=M\@V@?='3U[8H_0-OD7?'JDZ=X2G"JN[3I(V/RY/E>3A21SQNR,^M?E
M<U[/-<XA?;$2?WML_5\*^;*LJE:W^SQ7W)+]#EM$)"W"@;<-&>P&,,!_(U]?
MPXU[/%1ZJ4'^$O\`(^2XG7OX.73EFON<7^IN9'&?T]J^EV/E?T.L\(HLEUJ,
M0;:TFDW:)VRQV#].M?'\:)K+L-*VD,3!NW3W9GU_!C2S*O&]G+#RLO2</R/C
M+QO'LU:+J#]E3=V!VRRJ,#Z+2P+_`'+_`,6GW(^EQRM5CT]U?FSU/X4N#H%T
MBGE-2E++W&Z"WVY^NT_E7T>`M[&2[2_1'PV>JV*INUDZ:M\I2/3OG'3^E=RT
M^1XBT\@Y'WCC\J-OD&WR#Y??_P#51MY6#;RL)\@]>/7C&*-OD&PO(^[@`?A1
ML&WD(=X!^A]!CBD]GY(<?BCY-&E\/_\`D`>,_P#9M)/PS97'^%?D69Z8S!_X
MW_Z6C]JI_P"ZU.EH?^VE+X>''B2S]K>[_2)J,STPL^EG'\SDR[_>H_X9?DSG
M/$'_`",&M_\`85N__1KUU833#4?*G'\D9XC2O4\I2-:SP+:$#@B,?I7Z/EVF
M!PO_`%[C^1^8YGIF&+_Z^R_,M8;\OZ5V;?(X?T$P_;C'N!TIK0/T#I][]*-O
M*P;>5CO+)Q'X%UE@,@0WZXZ??C1/ZU^7<3K_`(R*BMOW='\'(_4^%7;A^IY5
M*WY1/#[?BX7_`*ZH/_'@?Z5U87_><.NTX?\`I2)QFF%Q'_7N?_I+.TY['^F,
M5^C['Y=M\@PP]L>^,8HV^0;?(`&'7''T.,4;>5@V^1;L0AO;-2,@W5N,=L&5
M!C%<N-;C@L6UHXT:K7RA(Z<$KXS"+=.M25O+GB7?B\P^UZ4<XVQ78],!90!_
M*OR3(E:G6Z:Q_)G[7BM.3I:_Z'Q%?,IU"\92"K7-P1CH097P17WU-6IP6UHK
M\CY6H_WD_P#$_P`SZVTI'32]-4C:5L+12,XP5MXP1^&*^DIZ0AY17Y(_.J[7
MMZUMN>=O_`F7\/Z\>Y!_2KV,MO*P8"]1^5&WR#\+`-H[=/TQ1L&P;@.`-OTQ
MV_&C]`V^0@!['^G2C;Y!^@N']<?B!THV^0;>5A0N.N./3':C;Y!M\A,J.W3^
ME&WR`-P'08_(=*/T#\+"9]"1]>.E%K!^AF:N2EFW7YG5>/SY]N*\G.9<F!DM
MN:48_K^A[_#5/GS2F]+4H3EKY*RMYZGH'PB1DL]:G55VM=6\1/&[]U`[`?0&
M7CZFORW.W^\P\?Y8R?WM+]#]8PFD9?XE^";.!\;3)-XGU5E8,%FCA#8VX\BW
MB3D'N,$9KOP$>3"45M=-V]6V>3BW?%5>RLON27X'K7@'=;^"]*GZ![26Y;(Q
M@3RS7)./XE'G=>_6O'SKWLRJ07V/8PM_AI03]-5JNC/0RG3!4Y;<SJS^^K-K
MY6M;R/",^;>*3_RTG5CM']^<L2`>V*^JP$.;%86G_P!/(+[FO\CYW'3Y,)C*
MFW+3J-?^`NQUP&>G;\,8K]'V\K'Y@*%;ID#'TXQ1M\@V^0`L.I`Q^F/:C;R#
M\#I_">TZJ8\X\ZRO(CV.#"3\OO\`+[U\OQ='_A&G+_GW5HR_\FMK]Y]-PB[9
MQ3C_`#TJL?\`R6^GGH>1S)Y-S+'T\JY<!3U^64@;N!S\OI7S-&6M*7;E?Y,^
MQJQLJL-M)+\T=J`,#:!V//.*_34]%T/REZ-K:V@98?A_2C;Y"V-#QJ-_AKPG
M*QY4W<0P0,`-%P?<;`*_,,7'DSS-XVY4YPE]\4[_`#O<_4LO=\DRJ5[\L)1O
MZ2:M\K6.0T1SON%Z*%C/OP6`'Y&OI^'&U+%1Z6@_QDCYSB>*4,'+JG-?A%_H
M;_R_3'X8Q7U.WE8^0V\CJ_!K1KK&P[@9;.YC7&#R54\CL,*:^6XO@Y9.VMJ=
M:E)^EVOU/J.$)*.;QB].>E4BO71_DCY`^(:"+5X$')2*9-V,$A+F55X%<F7.
M]%OS3M_VZCZ['JU2'DG^;.[^$KC^R]3B!^=;Y&9?16@55.<>JG\J^DR]KV<U
MU4OT/A\^35>@[:<C2^39ZSAQ[8]?:O0_0\']!<@=3G'IVQ2V^0;>0GRCL?P[
M8I[?(-O(/D].GK1^@;"X;MT'IQTI;>0?A83#8Q^'TH>PUHU_=_0TOA_A=!\;
MID96U8>XQ978SCTX-?D6:KEQN#7\M1K[IQ/VFB[X.;6EZ:=O^W#/^'G_`",E
MG_UPNQ_Y"-/,_P#=)^3C^9S9;IBH^49?DS`\1*T?B'6U8;2-4N3CT!E<C]"*
MZ,+;ZK1_Z]Q_0SQ"M7J^4I&K9D"VA'0B,5^D9=_N.%Z6IQ_(_,,STQ^+Z6J2
M_,LX;\OZ>U=FWR.'8,-VX_3I36GR!:>5@PR_>(P/QZ4;!^AW%OC_`(0'6\<8
MBN_;H(J_+^)M.(Z'E3H_G(_4N%M.'JG_`%]K?E$\4M0#<1#H#-'_`")_I79@
M8\V,PT;V]^/X.YGF$O9X/$RM?EIRT^31V6<]#C'Z5^B;?(_,=@`8?YZ8I;?(
M-OD&UNQQ]3Z4UI\@V^1H:6F[4M/1CC=>VHR.,?ODKAS*7L\NQTDOAP];_P!-
MR.W+8\V88&&R=>BO_)XD/Q<_Y"MDWW0=/EX)X&VZF!/YU^69$K4*GE/]$?LV
M+WCTLCXHN.9Y<<YE?&.<_O&QBOO(Z**[+]#Y26DI=+-GV'9`BSM%SM*VT`*G
M@@B)01CVQ7T<=(QZ62_(_.JG\2=OYG^9:VL/PJMO*Q&WE8`KCN`/\*-OD&WR
M%X7\/PZ4;?(-OD("H[=/Z4OT#;Y!N`XQMQ3_`$#;RL(!Z'I_2C8-A=K#IQ^.
M,8]J%I\@V^6PH5AU(X_I1MY6#;RL!('&/Z=*-OD&WR`,!T`X_I1MY!MY&'KC
M_P"C1K@\R_EA3V_&O"SYVPU&/>I^47_F?5<)Q_VW$2_EHV^^<?\`(]8^%,7D
M^&[VXRI674)RR@88"..W7D]\8)%?E^<.^*A%:<L$OQ9^G8;2GVU?X)(\1\1W
MAEN]9O,XW37L@+`#[K.$!4>H"CBO>PE+W<-22U]R-O6QX&(J)2Q%5Z*/,_N3
M_P`CWJQ5M'\`V"J65[70(E=259U9;6./'ID,M>!COWV=XFSNOK,TO2,FOR1Z
MV7WI930=N5QP\'\Y1YOS9X19<WMN,?=D7/;[B,W\\5]?E,>;,,*MN63?_@,6
M_P!#Y;-Y<F68M]7%1^^27ZG7[O;&/PZ5]_M\C\YV^0S(]Q^M&P;?(?A?IC\.
ME&P;?(W_``NPCUNQP>6:1!CC&Z&1<_A7S_$\.;(\<MN6,)?=4B['O<,S]GG>
M"ZW<X_?3DOP/.-<B\C7-7B&2%U"Z7<PP3MG<9QVY-?%85WP]![>Y'3Y(^^K*
MU:HOY92_,Z.%R8HR`5!C0CV^45^H4)<U&C):7A%V^2/RG$1=.O6A?X9R7W29
M)ENP/'M6OX6,4OP-/Q3F3P9H+8V^1J%U&6XXR)G4>O.WH/[M?FF:1]GQ#C]?
MCITI6_[=@OPL?IV32Y\@P.EN2=2/_DTW^IQ&C[5N9%)(S$-HY_A()KV^'I*.
M)JQO9RIZ+T:/'XDBW@Z,DM(U-7ZQ:7WG2@(._3T]J^PV/B=OD=%X598M;M,`
M_,)4&#@C=&W^%?/<40Y\EQ6MO9\DONDCZ#A>?L\YPNE^;GCZ7B_\CY9^*<:Q
M:[Y<:D)'/?HO4XVW0P,^PKQ\I=\.GU<8/_R4^XS%6J1\N;\T;OPCE`CUB($B
M3S+:3:`?N!9%SG&.M?3Y>TE46ST/BL_B[X9]$I+YZ,]F&X>P'KQC%>EMY6/G
M/PL+A1^'IGM1L`F$'X?THV\K!M\A<+_"!^.>U&WR#;Y"?,/;'IQTHV^0;?(,
ML/7CT]J/T#]#2^&ZAK/QJI`(-FF5/(/^CZAU%?D6<Z8G"VTM6E;_`,#B?M.%
M7^RM?].H_P#I!E_#^3R_$NGC!.];J,=L$PNV?_':>9+_`&2KY.+_`!1S9>^7
M%0])+_R5_P"1E^*N/$FM_P#82E_0UK@_]TH?X$+%?[Q5\FR_9[1;0XP#Y:]>
M*_2LNTP.%\J<?R/R[,],?B^EJDOS)_F'_P!:NW;Y'#MY6#YAZ\?TI;?(/T`!
MQV_.G^@;>5CNHEV>`-8.?O07AX[8*KC_`,=_6ORWB25^)*:M;DA17X-_K8_5
M.%X\O#LG_-.L[=K-1_0\1M#_`*3;>GG0G]&KT,OTQV%\IHY\S_W#%_\`7N7Y
M':Y4=/E_^M7Z%^A^9B?-_P#J..GM1MY6#]`Y'K_^JEM\@1I:,DCZMIR@8_TR
MW//&`LBL?T%>=F\E3RK,)/98>K^,&E^9Z.41<LTR^,='[>E^$T_R1D_%QV&M
M1QECL72`R+V7?/<%L#W('Y5^:9$DL,]-?:?DHGZ_C-)>D?\`,^-D!,\:J,EI
M0JJ.,DR#`_6ONHK;Y6/E9-)2Z))GV5%M6*)<;2L:#G/!"@?TKZ):)>1^=2W?
M:['\]CT]..E/;Y"_"P88>O'U[4;>0;>0`/Z'`]:-@V'8`Z]J-OD'X6$&P=NG
M]*6WE8-OD+E1TXQ^E&WR#]!G/8_TI[>5@V^0N&'KQ]1TH6GD"T\K``__`.OV
MHT0;?(=@#J,8_#I1M\@V^1SNO,%2W4#'S.?R"]J^=S]VCAH^<W]RBMOF?9<(
M1_>8V6UHTX_C)_H>V^#$^P>`%N"Q(:UN[H@*4(R9S@'NP`7GCM7YCCOWF8N.
MUI1C^1^C4_<P]]K1D_Z^X^<+]6N56'(#7=W:P?-D`M<W<,1#D9^4K(<GW-?6
M8&*^LT--(/FMY03EI]VA\KC)-83$-:.47%/SD^5?GJ?0WC)TM/"K1+M4&&WM
MD16*#YY,C:"/F`0=/2ODL(W6S&52[;<JDW??5MZ]MSZ2LE0R]4]%RQA!);:)
M+3[MCQ+2D9[U2/\`EFLK>OH@/ZU]YD,.;'*72G"3^_3Y;GQ/$%14\N<-O:3B
ME\O>?Y'5X"]1C'X8K[78^#V^0@*CMT_I1^`!L/KC'X]*%IY6!:?(T='80:KI
M[\MMNH?E&5SE@N,_C7G9M3]KEF.IZ1YJ,]_*-_T/0RFI[+,L#.WPUH:;;NWZ
MG*^,4\OQ3K:8&W[8[C`Q@NJS$=>Q<?E7YO@G_LE#I:*_"Z_0_4,0DL15Z>\7
M[*4&U@/7"`<Y&"O&.?I7Z9ETN?!89WYO<2OZ:?A8_+LSA[+'XJ-N6U1M+R>J
M+0?G'3Z<=*[;6^1P;?(T-<_>>"8_GR;?6`%0\A?-AE`&/Q)%?GF?1]GGZER\
MJJX:.O=Q=OPLD?HO#LN?(^7FO['$2T[)JZ]+WN<+I)/VQ.AW(PSZ#;D?C\M=
MN12Y<?&-OBA)>EE?]#GS^">6R=[<DX-+YV_4ZK9COT[`=,?C7VVWE8^"V^1L
M>'I/)UK3BO\`S\(ASZ."I[]<$UX^?P4\GS"+T2I2E\XZK\4>OD$W3SC+W'2]
M6,?D]'^#/G3XQQK'XBG$:;46^O@`,X!,D38Z]>IKYG(W?"0UUY(?DT?HN9JU
M2-E9)R_0/A)*L=YJT6<.UO`ZK@GY4D8,<]L%U[]Z^JR]VE46VB_!GQ6?I^SP
M[MHI27X:?D>Y_>]1BO4V^1\QM\@V8[]/TH#;Y!L_VL8_3'XT;?(-OD&T)ZG]
M/TH_0-O*PF[';I[=,4;>5@V^0N\J/\\4?H'Z&G\->+3QK_UY1?A^XOQ7Y%G6
MF)POE6E_Z7$_:L+_`+I_W"C_`.D&)X$./$VE]L/<^V,6LM7F.F%K>5O_`$I'
M'E_^]4OG_P"DLS_%?'B/6?\`L(R_H15X+3"4/*"'B?\`>:WE)FA:(/LL!S_R
MS7CIC`K]*R[3`X7RIQ_(_+\STS#%^567YEC=CMC%=NQP;`&(]!C^E&P;"%S_
M`/6],46MY6#;RL=SN"?#S5&QUBNDQTQOF5`?P+9K\LXB7_&3+RC1?W0O^A^K
M<-/EX<73WJW_`*78\2L%+75N!V>/IVQNKTLN3>.PJ2^VOPW./-&HX#%7=E[.
M2_1':^6!U;_ZU?H.WE8_-?T#[O0=/Z4;>5@V\K"!B/;'X8Q1L&WR-C0"S:UI
MBCG_`$N+@`D@!LDX]A7D9ZU')\QU2_<37X:'JY&G_:^7V5[5H?@SE_C&[?VU
M=1X"B#0HU0C()SY[Y)]<D]*_/<A5L/#SJO\`#E1^LX[>7E!_J?(]BC27]C&@
M+.UW;JJCJ2TJ`#FOMX+WHKS5OO/E*K4:51O11C+\F?9"QC`R<8`&,8Q@5]$M
M#\]'!0O3_"C]!;?(3<1VQC\.E&WR``Q'MC],4MOD&WR&;NV,_P#UJ=K?(-O*
MP\*/I_3%'Z!^@;!QSC'Z8HV^0;?(4(J]#T_#I1^%@6GD(21T''MSC%&WE8-O
MD(&(]L?A2V#;Y";B/_U4_P`+!^!R^O/F2),!=L;-^)/`Q^%?+Y[+]_0A_+%O
M[W_P#[SA*GRX;%5-?>J)+3^6/3[SWV1?L/PWP-V1H$2_-\I#2VD:G(_A(:0@
M?[H]:_-5[^9OI^^>WE+_`(!]W5?)A)=+4_S3/`-(MTNM=T.W<95M3MY679O&
M+59+KE>X)@7KTZ]J^HA/V,,15V=+#UFNFO(XK7H[RT\SYFI#VD:-+5<]>C%^
MGM(MZ=59:^1Z_P#$9]FCV47W=]Y`I3&>(K9V.#VPV*^:RE?OZC_E@_Q:/H,Q
M=L-36W-/\D_R/*]&7$DSCJL:+WXW,YZ?117Z+PY#W\3.WPQC%?-M_H?GW$T[
M4L)2_FE.5O1)+[KG0;B._3^E?5;?(^/_`$&Y_P!G'TR.E&WR#]!PW?0#UXQB
MC;Y!^%B>!A'-"^<;)8VXX(VL#Q[\5E6CST:L+?%"2L]M8M:FE&7LZU*=VN2<
M7IOHT]#*\<J$\4W[JH43QVTJX_Z:6L')'8Y1LU^5X)<N'C#K3E./W3:T\C]:
MQ#O5YME*,)+T<5^(W2&#64>0,J67'H`V1GWK]$R:7-E]%?RN4?N>A^<Y]!0S
M*M;3F49?@MO+0T3E>@`'L/2O5_0\?;Y&M/F3P5K:;`QM[RSG5B`2N3L+`$<;
M1W!S\U?!\3QY,URZI>W/2J1MZ._XW_`^]X5ES9;CZ?+_``ZM.5_56V\K?B>=
M::S"\@V\`[ER.,[4(/ZT\G?+F-#6U^9?^22-LZ2_LS$Z?#R->7OQ.O4,.O&*
M^[V^1^>?A8T=(.W5-.VG!%Y;].,9E4$?ED5YV;13RO,$U=?5ZNGI!V^YG?E3
M<<SP#3Y6J]+_`-+2/$_CK$Z>([AMH51>/G`V\M!$5X)[X)S7Q?#S_P!D@NJC
M^4F?J&:JTH]$F_R1SGPF=5UN_B/WFTXE<CCY)X=WTZBOK\`[5)+^[I\FCXO/
M4_JU)](U/_;78]].X=L8].,8KUEI\CY3]!!D?_6XZ4;!MY6##]@1CIVZ4;?(
M-OD/&0.>,?IBC\+!^`?+^7X=*6WR#;Y`-@[=/QQBGMY!M\C2^'3J(_&\?0FQ
M#CC`"JE^OYY85^29XO\`:J+Z*O-?^3H_9\!_N$/^P>G_`.FS"\"\>)M-]I+H
M?^2DM/,-,+5_[=_]*1S8#3%TOG_Z2RCXLX\1:QVQJ$WMT(J\%IA:'^!#Q.F)
MK?XF7K,/]E@P,#RU]NU?I67?[CA?^O<?R/R[,_\`D88ORJR_,M\#KV_'I79M
M\CAV^097TP!^&,4]O*P;>5@R@Z`<>W3%+\`_0[:0_P#%N]3'^S-^EU'7Y;Q#
MIQ,O*-+_`--GZIPU_P`DXNEIU?\`TX>+:6/])@]GQ^0:O6RG3,,-TLW_`.DL
MX<Y_Y%V*\HK_`-*B=A@]A7WNWR/SFWX"@,/8#\,8H_0-O*P[Y1_GTI?H&QO^
M%R!KNGX`XE/X81J\/B73),?TM!?^E(]SAO3.L#TM)_\`I+.$^-$F[6-6`!4Q
M:'"F0<9)MWE!&.G#X_"OALA5L/1\ZK?W-+]#]0QS_B=+0_1GR[X?C:36]*CC
M4L[7UKM48&=LJD]?0`U]M23]I37]Y:?,^3Q34<-7;=DJ<OR9]=A2/\],5]!^
M%C\_V\K!M;L.G]*%I\@'@,O7C_ZU+]`_0,J.W3Z8XHV^0;`&4=NGH.F*>WE8
M/P$)'^[^G2C;Y!^@W![<_IC%&WE8-O*PN".W2EL"$"OZ8_3&*>WE8-OD2`8Z
M]OZ4;?(-O*PF5';I[>E`;'&:XV^]95`&U$48XSD#'\Z^.SF5\;)=(1BOPO\`
MJ?I/#,.3*Z;U]^<W^-OT/H7Q819>!#`O\5G909/7(:WCVY7C=A/TK\^P?OX]
M/M*;_P#2F?5XQ\N%FMO=C'\CQ;P:AF\6Z1&HRT?VVXZXP$L9;?G/50]R@(]Q
M[U[^*?)@<=+;]W&'_@=6FOR3^X\6@D\3@H[6JREV^"E4?YV/0/BB^V/3(\?\
MM[V0X.%/EK&@^7U&XUXV3KWJ[VLHK\_\CT\S=J6'CYO\D>=:(I\N=NP=$_[X
M3/\`[-7Z5P[&U#$2VO.*^Z/_``3\YXFE^_PL/Y:<G]\K?^VF[PO;I7T2T^1\
MQMY6$#`=@*/T#;RL-(/^?:C;Y!^@!2,8ZCZ<8Z4K:6!:>5B'QT@.I6$X4C[7
MI-E(7_OM'#L+$=L$`=NE?E=./LZV.I6Y?98FM'E[+G=D?K*DIX?!5%KSX>B[
M]_<2,_1B!;-GC;*1_P".K7W'#[_V.4=N6H__`$F+/A^)(\N.IO\`FI1_"4D;
M&X#MTKW=OD?/;&[9KYWASQ3!NVA;.";:0#GRW=L@?\!`KXGBU<N(RBI;[=6%
M_50LOS/MN$7>CFM.]K0I22]'-7_)'E^G$+=6G&`'P.Y&=P'\Q7+E;Y<PPO\`
MCM]Z:1Z6:J^6XQ+=0O\`<T_R1V17WZ=OI7Z!M\C\WV^1:L`5O;(_=VW5N2<X
MP!,F3GTKEQRO@L6K7O1JJW_;DK'3@GRXS"/X5&M2U])Q/-?VA8776&E("J6L
MG'094P,F0!_M(1^%?GW#;2PZC?5<R_&_ZGZUFJVZ)-?E8\W^%;JOB.56."^F
MW`7`XRLMNQ^G`K[3`:5FO[K_`#1\5GB_V./:-2/Y21]$[@!T_P`BO77Y'R*_
M(-P';^7&*-O(/T#?V]/TQ1MY!L(5]#1M\@_00*1_G'2C;RL&WR#8WT_^M1M\
M@V^1I?#50USXMC8?*U@$;'&06NU/(]J_)<^TKT^EJ]3_`-*/V?+U_L5-?].*
M?_IM&+X'&/$NG>TMQ_Z2S?X4\PTPM7TC_P"E(YL!_O='I:__`*2S/\6''B/5
MQTQJ$WMT:JP6F%H>4$/$Z8FMY2-&S<"UMQV$2?H*_2LN_P!QPOE3C^1^79GI
MF&+Z6JR_,L8!Z<?TQ7;M\CAV$VD>V/PHV\K!:WE878W';%&WR#;Y';.NWX>Z
MBO\`LS?^E40K\LXA_P"2F](TO_39^J\-:<-K_'5_].'C.F_)=PCT=OT7->KE
M/_(PPW2S?_I+.#.?^1=BO**_]*1V(?'M^G2OO?PL?G.WR$+]CV_2GMY6#;Y"
M``],C].E&WR#;Y'4>#X\Z[:Y`;:DS+GG#+&<$>XKYOBN3CDF)L^6[II^G,M#
MZ+A:,7G.'NK\L9M>3478\P^,\N=5U\H2&CTRVC;C&"+1,@>VUJ^0R%6H8;SG
M)K_P)GZ1F&BK6TM']#YX\'QM)XFT41J6*WL;$#`PJ?,QY]%!-?:X=/VU*W22
M_`^0Q[4<'B+NRY&OOT1]7[\=.WK7O;>5CX3;Y`'P.*-OD&P%O_U<<8H_"P?A
M80;3TR*-OD'Z"A".G;^E'X6#\+!Y?OC']*-OD&WR'!-H^GZ8H_0/T&EL<#C_
M`.M1M\@V^0!R/P_3%&WR#;Y`7]O:C;R#;R&C;[C_`.M1M\@V^1R-Q&;G6XH`
M`WF7EO#MR%SEXUQG(QW':OA<VG;%XR6W)_[;%+\+'ZID$.3*\#&UKQ;^^<G]
MVI[M\3)A;^';6V0[4EEMT5<9RL:^:>>V"OUXKXG*X\V)E+^5-_?H>WF$N6@H
M[<TE]R/,OAK$;CQM%MP$M-'O)R3P5,MS9Q@C^]\L<H(["O;S#W,IQ,OYJM&"
M_P#)YM6_[=7W'E85WS##0_DI5IV_\!@O_2FC9^)ER'U"SA!7]S:,Y`R&S/(#
MSVZ*,8]Z\[*(VI5)6^*5ON7_``3OS-_O*4%]F.W:[_X!R^C9CM6Q_%,[>O`P
MH^G2OTS(8<F!OMSSD_NLOT/S3B*?-F'+_P`^Z<8V^^7ZFKNQU`X_I7M'@_H)
ME3QR/I[4;!L.#D=L?ITH_0/PL&\KVQCWZ4?H&WR'^-E)M/#%R,YFTQH6?HN(
M'4$`XP&4,0:_+JJ]GFN<4[<JCB')+K[VOX]#]4PCYLJRJ>[^KQC_`.`:6^5M
M3!T7F*8<KMD7]5/^%?7\.O\`<8B/\LXO[XV_0^2XG5L1A7_T[DONE_P3;"'\
MOTQ7T6WE8^8V\K'2:(A.F^)X=H??HLY"^\:N1@8Z\Y_"OB^,5:GE4[VY<3;[
MXK\N7\3[/@U_O<SA;26'3^Z32_/\#R:Q^2XM<#A94')Z#(X_6N#+WRXW"V_Y
M^P_.Q[&8Q3P&,C_TZF_N3?Z':[\<=`/TK]#_`$/S3]":W?9/`3P%EC)[X`=<
M\5C73="M%;N$TE_VZT:T&HUJ+V49P;^4D<;^T/`WVI'+#9]DL9%[L0);B(CV
MY/Y5^:<-22@XVLU.:_"+/V'-4^1/_"_T/&_A@P7Q3$I_BL;M%QZJD;_EA#7W
M&!TKK_"['Q6=+_87_=G#]5^I](;"/_K^U>S^A\=^%A?+]\>WTH6GR#;Y";%7
MN>.W3%`&#XC\3Z/X4TJYU?6+N&TM;:*1U621%FN9(T+K;6L;LIFN&QA47)YY
MP.:NG3G4DH05W^7KV0/W5VL?*]Y^T;XWOA_:'AWP,/[%@G:.2YN(-1U`/MY\
MM[FT2*&WDV%21\^,UZ*P-&/NSK>_V5E^#NS/G:V5K&MIG[4^G_)%KOA2_M)%
M&)9-/NX;@!AZ6]TD+*/8R$CWJ99=+[%1/LFK?BKC4[=+6/K7X0:A!JT.M:I:
M"06VHZ+;W]N)5"2"&Y6>:,2("0KA'&0"<'O7XKQ'!TL4J;WAB:D7\I6/VC+)
M<V7T)?#S8>F[?]PT9_@IQ'XFTWC.ZXD08[%[:=0?H,TLP7^R5>EDG]S1SX'3
M%T?5_DRCXO4Q^)M74X'^FR-QV#A77_QUA58%WPE"VEHK\-"L3IBJWJ:-D@^R
M6YS_`,L4_05^E9<_]APOE3B?E^9W688OI:I+\RQNV\`?Y%=NQP;>0F\_E^&/
MRHV\K!MY"[B.X_PQ2V#8[JZD"?#NX)YW(R>F-U^B@_05^4YXO^,GJ]+>S_"C
M$_6,@?+PW1_[B?\`IZ1XSIJ@WT(_VI/TC./Y5[>3)?VC0TVYOP@SRL\;66XB
MVGP?^EQN=;LQWQ^G2OO-OD?GGZ!Y8'?_`".E&WR#\`P%'&>/PH_0/T.O\#KY
MFM@L2HBM;AU'`R=FW!SVPU?*<8S=/)I12^.K3B_*UW^A]1PA34LWB[V=.G.2
M_!?J>/?&5@-4\2["#^XM8SC!Q_HL",/J,FOFLB5J&$TM9R?_`),['Z#F.BK>
MB_)(\.\`(Q\5:9L7/EO([=L(L+AC^%?:857KT_*Y\;FK4<#7OI=)+[T?4((;
MMC_ZU>YMY6/B-OD."8''&/TQ1MY6#;RL($'KC';I1M\@V^0X*%Z=OZ4@V\AI
M8CC[O:GL'Z"!CT]*-@V#<?7IZ<=*-OD&WE80-V(Z4;?(/T'A1]/_`*U&WR#]
M`V`=\8_#I26GE8%IY6'!%7\/TQ3V\K!^%CG]"@%YXPL8\*R_VB'*L=JE82SG
M!'?"?G7YSG-2SQ\[V]Z:NO6R/U[)X<F!R^%K<M*G=/\`PIL],^+$VR+28`Q/
MSW$I4<J?+$48S_M`.17S>3QUKR_E44OQ_P`CMS)V5&/>[_(Y_P"%$'_$W\17
MS':L&G6=NB[>07:ZE.'_`(?O+E>^`:]'.)*&5X>GLZF)G+?6T*:6W:\M^APY
M;%RS2I+I2P\8^5YU&]^CM#^K&1X[N#-XAN$YQ;I;0KD`8"QB0@8ZC+=ZRRR/
M+A(/9R<G^+2_(WQ\KXF2_E27X7_4BTY`MG;C&#L#>GWLM_6OT_+(>SP.&CW@
MGVWU/RS-9^TS#%/I&;BM;_#I^A>V#\J[]O*QYUA0BCVQ^'2EM\@V\K">6?7&
M/3VI@M/D)L5?7C\*-OD&WR+GC$"3PQX6E!.8Y=0@&!P"70C)]<)TK\SQ\?9Y
M]FD;-<WLIKYP6WE<_3\JES9'EKNGRJK'[INU_,Y71&V_:%S_`,\VP>,8W@_T
MKZ7AR6F*C?;D=O\`P)?Y'SG$\;?4YVM;VD;_`/@+2-W>1Z?KQBOI]OD?)_H=
M-X9)D?5H=VTRZ/>J!@G)"CL/0$FOD.,H_P"P82?+?V>*IN_9<LE^.A]=P=)+
M'XJ%^7GPTTEZ2B_P1Y#;Y$L9W$;9D/`Q@%AV[8"UXV&ER8B@[\JC4@[]K21]
M'B8WPV(BE=RI327_`&ZSN@OH<?I7Z0?EVWR'(@5E/]UE.![$5,E>$EM=-?@5
M!\LHO^5K\&<[^T&@DAMY@<!]+M75><C9>,,$_P#`_P!*_+N'O<J5J?\`)5FF
M_P#MW_@'[)F#Y\-"2T3A!I?-/]3P?X;/Y7BNR'(+6]XBXYY-LY_+"FON<%I7
MCZ.WW'QF<K_8*G]V4'_Y,D?2^X_EZ]L5[6WR/C-OD(6Q^'X8Q1^@?H>?>/?B
M9X=^'^GM<:G.MQJ+H#9:-;R*;ZZ).T-M/$,"GEI'P,`XW'@[4,/4K.T5:*WE
MT7_!$VH_Y'SOX9\%>-/C1KD7BCQ^UW8>%+207&F:7(KP1W4$CAQ;6,(*-%;-
M$J"2Z8;I!C:3G*]TZM+!P]E0LZCT;[>;\^RZ$).6^B1]?:=I.GZ39P:=IEI;
MV-C:H(X+6VC6*&-1V"J.OJ3DGJ37F2E*3YI-M]V:6MY6,'7_``?X*U6":X\1
M:'HMS#$IFGNKVVMXVC2-26D>ZPKH%&?FWBKA5JP:5.<H]DF_R%9=MCK?@_\`
MV:D>L1Z,(_[('AY&TTQ%S$+&/<MIY9D^8Q^2Z8+'.`*_)>)5+ZV^;XEBIW]>
M9W_(_8\JTR[#);?5J?\`Z0C-\'<>)M+]KL?A^YEJ<?IA*WE']48X'3%4.EG^
MC(/&O'BG5O:X'X8ABHR_3!T.EE^K-,5IBZOD_P!$?/.K_M"VGA#Q!?\`AO4O
M#ES<P:9)'$E[97L8E=7BCD+/;3Q*N1O(XE'2OU7),"ZF5X2I&HHN47HUVD^J
M_P`C\QSJ7+F>*5MI+_TE'8Z-^T%\-=65!<:K/HTS$+Y6JV<T0![9GMQ+$![E
MP*[I8+$0VBI)=FOR=CRU)>ECU+2?$7A_78UET;6M,U)&7</L=[!.P'3YHT<L
MO(Z$"N:5.=/24'&W=-%*WW&T$'Y?TJ=OD&WR.SU#Y?AW.!T7'_IRCK\ISO3B
M>MY*'_IB)^L9!IPU0Z6<_P#T](\>TTD7L&.QD_#,35[>2Z9C0])_^D2/)SW3
M+<1Y<G_I<3K`Q^N/QQBON[6^1^>[>5@R1WX]/3%`?H('(P/3],>U&WE8-O([
M;P,C'5)7&`$M)`W8C<5`P/K7QW&LU'*J<.LZT;?)2;/K^"X-YI.2T4*,K_-I
M(\+^+[E-1\3D=Y8%^F1;*<>XS7B9&OW.$\D_U/N,Q=HUODOR/*_AK$S^++8J
MI*I;7;OCC"A-N3_P)E'XU]G@U^_C_=3_`"/BLY:C@9]+RBE]_P#P#Z7P%^Z.
MGX]*]C8^-V^0PDY[@#WQTI[!M\AH)_`4;?(-OD!..YX_#I0'Z`&/`]/PQ1:W
MR#]!X`^F/PZ4;?(+6\K!M`QV_IBC;Y`M!P51^'U[4;?(-A#Q]W''Z8HV\K!M
MY$>2/48H#;Y"%B%)R1M!/'.,#TI-\L6^D4W]Q44W*,5JVTDOP(_AW`MSXMBD
M?8PBCNYOG!)).V,%>.&!DSV[U^59S4_V>L[W]I4_-M_H?M&!A[.-&"5O9TXJ
MWI%+\#H_BI)_IVEQC@QVLLAYP#YDX'3U`CZ_X5Y^3JU*L_[R7W+_`().9/\`
M>48]H_U^1=^%D*QZ1KUQAF,VII$I!^4K%:V&0/<,S@_2JSR?N8&EMRPJ3MU]
MZHX_=[GYBRB'[[%U/[U.'E[M/F^]<_Y'G?BF3S-=U-^PNI!P=W^KC2,\_4'C
MM77@8\N$H+;W4_OU_4PQ3OBJWE*WW:?H;-NHCMX5``VQ1CCG&$`K]2P\>2A0
MCMRTX+[HH_)L3+FQ->7\U2;_`/)GT'MG_/M6ZT,-OD,R5]1^8Z4?A8/P%WG/
MT_#&*-OD&WRZ#^HZ4;?(-BWXB7S/!VF$G:+;6)T4`$YWV\KYZ\8Q7YWG453S
M^M;7VN'IR]+/ET^X_1L@DY9%27_/JO.*^>OZG'Z+DW$Z=/W:YZ\;2,8^N37K
M\.RM6KPZ."?W/_@GF<2Q3PV&GUC-JWK'_@'2;%'<_P#ZJ^LV^1\9MY6.F\),
MJZL8MFX36=U%CZQYQ^.W'XU\SQ=#FR><K\OLJM*2^]K]?P/IN$I\F;PBE?GI
M5(_@G^ECQXYCEDP"I20C8>,;6VX_#!KYBG+EE3>]G%KY69]C-7C*/PW4EZ;H
M[A&.Q3PN5!QSQD5^EP=X1>UTOR/RN:Y)SC_+)K[G87>01[?4=*JVG8A:6\C(
M^.B>;H^FSN"I?1E/'0>7<P.,?BY_2OR_)X^RQ^-I+50Q$DGU^TOT/V*M+VF7
M8:I:SE0INRZ:19\\?#V01^+-*W9&YKE!CL7M9E7\.E?;81VQ%/YI?<SY/-E?
M`5[=.5_=)'U#L]\8_#%>WM\CXFUOD>*?%?XN:7X"LY=-TQX=0\67$86TL5W2
MI8^8=J7-Z(^A')2'(9R!P%.:Z\-AI56G+W:4=WW\E_F3*7+ZKH>9_#_X0ZMX
MMU&+Q]\49IKZ:]S<P:'=QLC2*0%M9+U%91;VRH`R6JHO&W=QE3O6Q4:4?889
M<JCIS+\;=WYB4>KZ=#ZQC588TBB41QQ(J1QQ@*D:(`J(JKPJJH``'0"O-+V\
MB.ZO+>QMI[R\N(K2UM8GFN+B9UCBABC!9Y)'8@(JJ"22:$FVHI:O1(-O*Q\4
M^./B%XH^+OB*7P!X(4+H9N75KF!V1M2MK4CS+Z]F;;Y.GJWS+&`-WR9W$A1Z
MU&A3PM-5JOQI;=GT27<S;;]U;(^V_@KI7]C1WVB-+Y_]F^&8--:8+L\W[,8K
M<R!<G;NV$XR<9K\4XFES8B<[<M\54E;_`+>DS]FRA?\`"?A5_P!0]-?^2)%7
MP@-OBG35'\-UQ[8BE`J,=_N=7_#^J,<'IBJ/D_T96\;<>*=7]KC\L0Q49?\`
M[G0]/U9IBO\`>ZOK^B/S=^*HA_X6-KOVCS!`+VV$WE;?,\H6]OYGE[N-^S=C
M/&<9K]EX>_Y$^#MNHRM_X%(_+L[_`.1IBO\`$O\`TE'I]GIW[./B*Q@A&HZS
MX3U!8DA9[N:X+/(JC,\TDD-Q:DL<Y(,0]AQ74WCJ;^&-1+HK?\!_F>8N3_#8
MMQ_`99T&H_#KXCV.I2#Y[=$F6VN-O!'^E:?=.58''6)/H*7URWNUZ#C;?_AF
M@Y;?"]CE=8\6?&_X7W5K:ZUKU[&)@YM(KZ[L=9AN(K=U5G42F65(\E1D^63G
M';C2%+"8A-P@O=WLG&WY(5Y1\C[[\`>)=4\6_`*Q\0:RD,>H7@NO.6")X(B(
M->D@B=8W9BH:*-#UP<Y'!K\6XBIQH\6XF$/AC[.W_A/$_7.'W?AG#]-:G_IZ
M1PUWXAT;PQ$-7UV]6PTZ"5(7N7CFD1)+@&*(%8$=@"Y`SMP._%>QD%*57,J,
M8*[C&;MZ0?\`F>1Q!+DRVM_>=->GOI_H=!H_C3PAKP']C^(]'OV.,107T/G#
M/0&!G60'V*BONI4:E/XH2C;RT^\_/DUT9U&Q?7I4;?(>WR%"(.V,>^*6P'=^
M`E_T^^^4[5L^N#@$R+@9_`U\3QPTL!A%>S]L[+TB[Z>1]IP2G]>Q+MI&DM?^
MWE8^<?BTY6\\2#KNORO7&,31$?D%Q7GY,OW>%Z<L%^3/L,P=H5?.7ZHX;X6*
MQ\1.RYQ'I]R6([`R0*,_B0*^PP*_?/LHO]#XG/&E@TMKU(V7HF?0^2/P_I7K
MGR/X6%#9QG_.*-OD`\*/I^G2EM\@V^0;%!],?TH_`%IY6'!%';I_2C;Y!L-.
M1T'3^E/\+!MY6(\D>V/KVHV#8,GU(_3I1L&WR#)'<_X8HV^0+3Y`&/?M_2BU
M@V&7)$=M.^=NV-R#C.#M(''UK#$R]GAZTK\O+"6OR.K`T_:8S"T[<W-5@K?]
MO*YI_":(/KM_*V,1:><97."]S%\P/\/W#]037Y/G4K8>E'^:I^46?L^&5I2Z
M<L;+\B/XF3+)KT48*XM]/MT;;G/S-*YW#/##?T],5.4Q<<,WMS3=ODDOT./,
M'_M"6W+%?FSK/AD@C\&3SC:?/U?4'W@GE8IWMU!'\+*ML!^&>]<^>:8FA#;D
MP]/3_$YS_'FN;9/9TZ\M+2KU/_)8PA^'*T>0:O)Y^IWC@Y$MY<%=H(R'N"!A
M3[#H:]C"4WR8>E:SM"-ON1YN)FHRQ-39)S=]MKLZ9>%`Y`4`<<8P/2OU"*Y8
MQ7\J2^X_)Y.[;VNVQ22O0D8IK\A;?(`WZ?THV^0?A8=A5_#],4;?(-OD&XCI
MQC^E&WR#\+%W4-T_@^_08'V;4[28L>RR1R1':,=>GIQ7PO$D>3-<#._\2A4C
M;_#)/7[S[SA>=\MQE.UO9UJ<K_XHM?+8XG2G"W8(R=R,/3IR./H*UR*7+CE'
M^:$DOEK^@<01YLN;T7)4@_QM^IU*M[?UQ7VNWR/@]O*QO>&V\O6K$@E=TC1\
M9Y+HRA3CL217A\1PY\EQR45+D@I:VTY6G?Y)'M\.S]GG.!UY5*?+]\6DM.[L
M>8:C$8+^^BW;C'=3(6''2=^<?A[U\32E>G2DM/=BTODC[^:Y:DX]I,ZVW0M#
M"Q/6-"?^^17Z7AI-X>BWNX1_)'Y9BHJ&)KQ6BC4FEZ*3)=JK[X_I6^WR,-OD
M9WQF`D\)Z+*_+-H]XOH,(;0IP/1J_-,)%4LZS.G#2,<3HO5RN?K="3GDN"E+
M5O#Q_!*WY'S'X)F6W\4:,YRRB[\L8QG+QO&._0,PS7UV&?+7I^3_`$L?/9E'
MFP.(2TM&_P!S3_0N_$_XZ"WEF\'^`5DU#Q!<3R:7<7\4;F.TF<^1Y6FE6!N+
MT2G:'QL0KD%CT^MP^#T56M[L(JZ7XZ]E^)\$Y6T70L_"?X)G0[A?%/CC;J7B
M1Y5N+2UFE^UQ6#D;OM%S(^[[3?[F/.66/:""6Y"Q.+YE[.C[M-:-[7_R01C;
M?H?3'7'`&.PXQBO/V^1>WR*=_=VNEV-WJ-[,MO9V-M-=7,S?=B@@C:21R!R<
M*IX')Z#FJBFVHK5MV2\^@;>5CXB\8^._$?QNU^T\&>"X+FST-I&\TRR-#]LC
M5@SWVJ^7E8;2)$RD)W$D]V(5?6I4:>#@ZM5IS6WEY+S\S-OF=EHCZK^'WPZT
M3P!HL%A8Q1S:@T8.HZJT2+=7DY^9P7`W);JW"1YP`HSDY->=6KRK2;>D5\*Z
M)?YEI**]#U3X;_\`(P>(Q_U#W'T_TE:_)N)_X\NEJ\OR9^OY'IEF$\J$?R.<
M\(C_`(JO3?\`KY/Z1S5CC?\`<ZO^%?FB,'IB:/E)_DRGXV_Y&G6/:X/Z0Q4\
M!I@Z'DOU9KBM,75]?T1X5XH^`'A[QE=3:\-8U33-3OL23[$M[JT+H@C7$#JC
MH,*O27UK]3R/&SHY;A8<JE&,7;H_B?\`6Q^8YU%/,\5T]Y?^DH\8UC]F/QK9
MLQT>_P!(UB%1E0TLFG7)P/N^7.K1Y_[;5[L,PI/XHRBU\U^'^1Y/(U\CR36?
M`_CGP=*6U/1M6TLQD@7D&]H..ZWEF[)C`Z[ZZ85J-3X9*7E_P&39QZ6L<S<:
MIJ%[=PW>I75QJ4\'DA6U&>:Z+1P$;(7:60MY6%V[0PXS6BC&*:BE%>2L+;Y'
MZU^#-=NM=^`.BZQ?06=M/J5J"+?3H7@M($76)(X8XXI)'*@10+GYL9Z`#I^$
MY\DN+<7&-TJ3BG=ZZ48IO2Q^P9''DX:PM_M*37SJR=OD?-GQU&/AWJ'_`&$=
M)_\`2E17TO"NF<4>G[NK_P"D,\+B/_D6U.EI4_\`TH^,K/2)I=(U#7#=1VEM
MI\UM:0AB_G7E]<;I$M[94Z%(8WD=R0%&P=6%?J#DE*,+7;N_1+J_R/SRWX'H
M_@AOC+/ITVL^#;OQ#=Z;IUQY$J17YN(1,J)(T:V%U.?.`1D)"1MC<.]85?JJ
MDH55&+DM-+?BMBES+;H=]:_M&_$/0'%EXE\/V%U+#E)!=6UYI5X67N2&:/(]
MH:Q>!H3UIS<5TLTU_7S'SM=-C[)_9N^+EG\2IO$D,.DW&E7>E6>GS3I)/'<P
M.MQ+,@\F551LAHFX9!P1SZ?F?B'AGAZ&6^\I*4ZMM+;1CT/ON!'>OC^EH4__
M`$J1YQ\3IRTVLF0EGFU-D#8'!6X.,\C^%,<5Q93&T:%M%&FOR/I\P=H3\Y?K
M_P``POA-$QUR_;'RIIC@G(&"US;[>/\`@)KZS`?Q9=$H_JCXG/FEAJ2ZNHOP
MC(^@1&/R_"O6V\K'RFWR'!0HX'3^E+;Y!MY6(R2/;_ZU/\+!MY6$!(Z?KR>*
M-OD&P9([XQVQC&*-O*P;";B.G;^G2C\`6@X'/8#'MBC;Y!M\AP7VQC\.E&WD
M`!`/P_I1M\@_0<%4=!T_I2V^0;&;JS%+"?'RY"+D#'WG48_6N#,Y<F!KOX=$
MM/-I'KY%#GS7"*R:C)RL_P"[&3_"VAU7PD0JVOS\@+;6L0XX#,9VR#ZC`&/]
MJORO.W:.'CMK)_DC]=PJUEY<IRGCNY$WB/5).HMF%O@#:2L$:IC!QR"",^U=
M67PY,+16W,K_`'O\#R\7*^)J?W;+[CTSP:ILOACI3G(+VUS>-M&UR9GFN#DD
MCY_WW7N17%G2YLXJ4U9<GL:>FWNTX+^D=.3>[EL:MW[WMIZZ/6K4:^Y6U/$(
M?WM[#G)W3(QR<'JTAR?6OI,NI\^,PT.TXZ;:1U_0\',JGLL!BI[>Y)+YZ+\S
MLP!Z8_2OT):?(_-/T%*`?A[=,4;?(-A0JCL.*/T`9M_#].E,-A-I';_(HV#;
MY&Q!`9_#GB>+9N:.UMKE0<`+Y,K;F&3]X*37Q7%BY:^45-$N>K!OKK&%EZ:'
MVG"+O3S2GVA2GY:.:;]3SC3"/MD'51EE`_X"P`_2L,GERYAA];7<E_Y++0]#
M.HWRS%*U^51EZ6G']#L1M7IV],#I7WFWR/SO;Y&EH\K1:KIS``;;R`?G(J_U
MKS<W@IY7F$7HOJ]7\(-_H>CE$G3S3+Y)7M7I+[Y)?J<;XEB\C7]7CVF-5O)-
MJ8P<%F;//8[@<^]?G6$?-AJ#O?W5^&A^FXA<M>HK6M)V-6QD'V2WQGA`/^^2
M0>/PK])RUJ6!PK72"7W:/\C\QS2+AF&+B]'[1NWD[-?@RYD$=_R`KNV^1Y^Q
M3^*0#^!=&)&XI::HFX@$@",87)[`J./]GVK\YDE#B+,4ERKGI.VW1:_\$_5,
ML?-P_@VWS-4YKOLW9?+L?%EW:7U_;3V.ENT5_=HUO9NDI@9;B0[(\3*P\KYC
MC=D8S7U6$G&GB:$I*\8SC=>1Y&-BY8/$06EZ<K?)?\`]S^%GP9TOP#"NI7Q3
M4_$UQ"HN+R0*\-CNP[PV"NN5;?PTQ.YMO&`<'Z;$8J5;W5[M..R[^O\`D?`1
MCR^I[6$"]>W]*Y=OD49VK:SIF@Z?<:GJMY!8V%HF^:YN'"(@'"J,\O(QP%1<
MEB0`":<8RFU&*YF]D&WE8^(/%7C7Q?\`'+Q"GA/PI#);>'X9VE5`6M_-ME81
M-J.L2AR/)56W)!T!;`#/C'KTJ5+!4_:5'[]OQ[1_S,VV]%HD?6/P]^'NB?#K
M23I^EHTUU<E)M1U&?8;BZG5`F`P4>5;+@[(AP-Q)R22?-K5YUI7EHH[+HO\`
M@EI*)WP?'M_]:L=OD/;Y&C\.6(\3:Z,X4Z;<$CH#MN8,?ED_G7Y=Q,OWU3RQ
M#_)GZ]D>F6X3_KQ'\C"\(L$\5Z63P#=;>G=UD1?_`!XBN?&K_8ZO2T/RLR,(
M[8FC_B_S*?C7_D:M8]I__:,=/`:8.ATLOU9KBO\`>JOD_P!$6]-0&R@YQ\GT
MZ$U^C93IE^&\D_S9^9YSIF6*Z6DO_247\*GX?TKTOT/+V^0QMKJ49593P5=0
MRD>A4@BC;RL&WR.+UKX=^!_$,;1ZKX8TF9FW?OX;6.SN06ZL+FT$<F[//WJU
MA7JT_AJ25NE[K[F*R[;'IO\`8.G>&?A)I^AZ3$\&GV"P16L4DKSNB/J$DI!E
MD)9_GD;J3Z=J_(\UG*?%&-E+5N6O_@J)^NY0K<-X);6C_P"Y)'RE\:[:>]\#
MRZ?:1-/=WNKZ1;VL"#+S3-=?*BC_`'58D]@I)Z5]7PMIF].6RC3JMOLN6WZH
M^?XCTRVIYSII>O-?]#Y)U>)-5U71?!_AN`O'9O!I<>SG^T=<N9$BU'4'9<[X
MWN`$C?\`A@@CZ<U^FP]R,JM1VOKZ16R^[?S/SWLET/T=\">$+3P1X8TWP]:?
M-]EC,EU-U-Q?3GS+J8G`R#(<+Z*BCM7AUJKJU)3>E]EY+8U2Y5;:QT-YI.G:
M@GE7]A97L9ZQW=K!<IQT^69&%9J4H_"W&W9V_(?R.R^%'@_PSX9G\07NA:+8
MZ7<WZ6<5V]E"L"S+$;J2-3&F$4!W8_*J^_08_/N/:U6HLLA.;E&/MFDWU_=J
M_P!Q]]P-&,7CVE9WHJ_E^\T/F7XC3F073O@23:F[X48`(EE9L>@%7ED>7D2V
MC37Y*Q]!F#]SS<O\SQ34M/\`'MY;K/X`;4UOK"3SK[^R[L6TYM7#K&K(94^T
MKYH!V`/R,XK[/)'1C6K>VLHN"2NM+\WX'Q'$-_88=+=5'IZ1?^:,N+XU_&CP
MNRP:[8-.L6`PUO0)K:0K&-I_TBW6WW9`R7._GG/K]%]4PL_@=O\`#*_X.Y\I
MS27E8](T']J71YEC3Q'H%[92Y`>?2VCNX`,<MY4\D<@'L"U83RZ:_AS32Z/1
M_J-3\MCUG0_C5\-]>PD'B.VLI<`^3JROIC#.1M#W06)F&.=LC5S3PE>G_P`N
MVTOY=?R_R*4EZ6/2+2^T^^02V-[:7<9P1):W,-PA!`(PT3L.A%8.,HZ-.-N^
M@_T+FS]/IVJ=@V^0",?YQVI[>5@V^0X(%_#],4OT#]!I;;TXQ^./SIA^@T,1
M[]N:-OD&WR%W'L<>W`QBC]`V\K&1K3%;%AG&Z2,<<="6_P#9:\G.7RX&?G*"
M_&_Z'O\`#,;YK3=O@A4?_DMM/O/2?A5;[-'OYB''VJ_AAR<;"L")DKQV+L#^
M%?E6=2_?4H?RQ?XO_@'ZQA%:+?9_DCQ_Q;.TU[X@F7<TC7-^BY&&.Z65(^!_
M%G:!CVKW<O@O]CI[+]VM/E<^?QD^7ZU4_E]HU?39.Q[OK*?V7X`@MA\I@TRV
MMP),9RR1PD'&/G_J:\&I/ZQG-:>ZE7FTUII%NVGHD>M0A]7RBE"W*XT8)I]V
MDW^9X;I48>_''"+(W3."JJ@^G+5]MD4.;'1?_/N,GMZ)>FY\=G\^3+G';GG"
M.]N[^>QUN`HX[?IBOM=OD?![?(C+=.2,=NF,4]OD'Z";B..G_P!:C8/T)`P[
M<8_#&*7Z!^@!@#U_R*-@V-[2,2Z?XEM\,WF:%=L%3@DQC<O3N"?YU\AQ=&U#
M+:BLN3%)7?\`>B_\OR/K^$)6Q&84]?>PS:2_NR7^9Y58L5N[9>FV8+SQVQG\
MFKSLL?+C\+TM-+[[K]3VLTCS9=C/^O;=EY6?Z'9;2.F./QZ5^@K3Y'YMM\BW
M8G9>V;9*[;JW)/3&)4)/X5RXZ/-@L7&U^:C55O\`MR2.G!2Y,9A)7Y>6M2=^
MUIQ,GQW#]F\4ZBI?)D\F5<`@`21(<$\\@+VK\MRYWPE+IRW7W-GZSC(VQ$_.
MS_`9I@+6<7H-PX]F;VK])R>5\OP_3EYE]TF?F>=QY,SQ/GRO[X1(M;US2O#6
MF7.JZQ>06=G:0R2N\LJ1M(8T+B&%78>;.VW"HN2217JPA*<E""NWT_KH>3MY
M)'/1^-;?X@?!RTU^QM7M81JNLV1MF=9I8?(241"=D4!)71D?8,XW@`GK7P&;
M47AN*:\).W-1HR3VNM$VO)--'Z=P_)2X?I\NO+.JFNSU=O+1H^<M)D^SZEI\
MQ7(BO;9RH."=LRG&<<=*]N#Y9P?9HXZ\>:C5CM>$E^#/L7>,#&!D9YXQQ7T*
MT^1^>[?(R]<UK3/#VE7NL:M=1VEC8P---([J,A!Q'&I(\R9CA50<LQ`%7"$I
MRC"*NV[)!MY6/A?Q)XO\7?';Q)%X5\/P&T\/K=?:+:VD3:L,4"E?[1U>XC#8
M(#.5C'R@R*H#-R?7ITJ6"I^TF[SM9_Y)&3;D[=$?7O@'X>:#\/M+%CI,):ZG
MCA.I:C*2]Q?3QK@L2>(H0Y<I$H`4-W/)\RM7G6E>3LH_"NB-%%1.[P?3_P"M
M6.WR'^AYA\4?B18_#K0S=%8;O6;MO)TS33*%9W(.^YG499;6)023CYCM4$;L
MCHP^'=:=OAA'=_DO4EOE1U'[-^LWGB/3[?5M1??>W^@W+W,@P-\OVZ-6<*``
MH..%'`&!VK\OXPI1H8RO".T:Z:^<6[?(_7.'9^TRO".W+:ER_<W']#=\-)Y?
MB_2XP<[-21,],[)67I^%>?BG?!57M[GZ(>%TQ-)?RS*_CB/R_%>KC.=TB..V
M-\$3`?@#2P#_`-CH].5-?<V:XM<N+J?+\D6--;%C;C./D_+FOT?*=,OPWDG^
M;/S/.?\`D98KRDO_`$E%[@^@KTMOD>6M/D-VXZ8&/3_"C8-OD(1M'H%')Z`8
M]?2@/T.GO[^SU/X907=C,EQ:O)&B31D,CF#49()-C#AE$D;C(ZXK\GS-.'$^
M,BU9J6W_`'"BT?KF4?\`)-X+_#_[DD?(_P`9M8N=#\&2WED%6\:]@M;>=AEK
M0W*7,,L\0/'F_96GC4G[OG;ARHKZ[A2"EFJB]E2FVO1QT^^WW'SO$FF7/I:K
M#_VXXG]F;P)#.][XXU*%F:UF-AHBR*P7S/+W7EXNX8?`=(E89P?,[BOOL?6<
M;48NU]9?HCX&"Z]MC[*+^W3\/TKRMO(TV^0;@HXI[?(-OD>D^!-JV>K3\GRV
MA.W.,[(IVX-?G''4OWV6T]DHU'?UE!?H?H?`\;4\?/9J=)6](S?ZGQEX_E61
M$;[IEO9G5"<D*?,;],@5W9=%QNOY8I7^X]C'M<L?\3L:'PBC8W6M/_"+>T7/
MN99B!^0/Y5]-E^DJGDE^I\5G[2IX9=>:>GR1[=)#',ABECCEC92K)(JNC*00
M0RL""""1S7IIVVTL?,_H?!W[1]GX<TGQ%I>EZ+H]AIUXUA]OU*>SB$+2>=+)
M%;1-&A"+A8G;A03N7)P!7L8!U)4Y2E)R2=HI^6YG*RLEI8^=8())YH8(AF2:
M6.)%'4O(P11CZD5W-\J[6(/HBZ^`7Q1\,[;[P_?VUZ543*VCZA/9W:E5W*#%
M,L89QTPKM7$L9AY^[.+C_B5U^!?*UMI8KQ?%?XX>#\6VJQZ@\=N1N77M":0%
M1P0;P0QNR]/F$Q^M/ZMA*GP67^&7Z?\``%S2C\CNM%_:JECC2/Q#X6$LBJ`]
MQI-YY0+`_,1:W:-MX[>=U'7GC&67+[%2UNDE^J_R*4_+8]9T#]H/X=:WMCFO
M[C0ISM7R]7A$,>YL#BXA>2+`)ZEEKFG@J]/:*DE_+_EH-27H>LZ?KNB:L@?3
M-6TZ_4\AK&]MKGIU_P!3(W3\*YG"4-)1<;=TU^92:^XT]H]>G3\*G;Y!MY!@
M_E_2EM\@_0P=?)2VB'K,.G;",.?SKQ<]E;"TX[7J+\(L^HX4A?'U9?R47^,H
M_P"1[3\.H1;^%;!MI7SKB]N6);`;9)+$I']T8B`_6ORC-)<V,DOY5%+[K_J?
MJ.'7+27S_P`CP.93>ZC'"5_X_-6M+=U9B,K<ZA$O+#D'#GFOJ<(_93I2_P"?
M,>?3_IW!RTOI]D^8Q2YZ5:.WM'RZ_P!^2CT]3WGXA.8/#*0+_'+:1,<`XVR;
M\9/083MZ5\ME[]IC>=]IR^__`(<^AQB5/!N$=$N2*7DK?Y'BFC?\?,S=-L3#
MKC&Z48_1*_1.'8_[17E_+32^^2_R/S_B:7+AL-#^:HW_`.`Q_P""=)O/'&,?
MY]*^MV/C-O(3<.A&/TQBC]`V^08![GCI[8I[!L-Z?A1M\@V^0F0.@QC\:-@V
M^1TGAEO])U"$D@7&D7\(`&228@0!QU&"?PKY7BZ%\KI3Y;^PQ%*5^R]Y7_&Q
M]3PC/DS2<.;E57#U8V[M6:7EM?Y'D]J2+B%B"=MPO7CC>H&>GI7AX-\F+PS_
M`):D-/\`MY'TV-C?!XJ.W-2G_P"DL[O`'^?Z5^C;>5C\PV)(&"31-C[LB,!T
M^ZP/]*RK1YJ-6.W-"2^^+1I1?)5I2_EG%V])+[B+XF1B/Q,CA=HFT^WE;@C<
MP\Q,Y/H%`X]*_),LNL,XW^&<E^1^P8W^,K*W-&+_`#/,_$7Q"\/>`?#_`-NU
MBZ4SEI19:7"Z&_O7#XVP1,1MC!.6D;"J,\YP#^G<.T9U\#3C#:,YIOI'6_\`
M2/S7B&T,RJ:6O"FUY^[:_P"%OD?)MK:>/?VA?$+SW4[:?X;T^9G1G1SIVF12
M,J^1:HH7[9J+1+RQ.>,L54@'ZMNC@::27-4E][]>R/`UEZ(^X[;PAI7A3X1/
MHGA^U,%K9:J9)RSLTD\\\"(]S*SL=\CMLSC`'```%?E6?SG+B:E5J/\`B8:/
M+Z1E+2W2UF?IW"S3R2K".CA7G?YQBU^9\F0MY5U&Q!_=7*DKG!^209'IVKV(
MNSB^UB)J\9QVT:_-'U3KOB32/#.D2:QK5Y%8V4$6[=*P#RR>672W@3K-</M(
M5%!)/L":^FIPE4:C!7;M_7R/SJ7NM]+'Q%X@U_Q3\?\`Q;9:-H=K/8:+:'Y(
M)9&>ULX2Y\W5-4:(!6F*@!4`8C`1,DDGUX0IX*DY2=YO[_)(QNY.RTL?9?@#
MP'I'@#0;72=/BA>Z$:G4=2$0CN-1NN2\LC$EA&&)"1[B%4`=<D^76K2JS<GH
MELNB1HERKT.XZ=L`?T]ZR_0?Z'!_$+X@:-\/M#FU*_DC>]DCD72M,60+<:C<
MJ47;&ISB*,R*TCD85?4D`ZT*$JTU&*LEN^B7];";45Z;(_..^N_$OQ)\523;
M+C5-<UFZ/DVT*EMB@$I!"@XAMH85]@JH6/<U[J5/#T[:1A!;_P!=69:MGZ=?
ML_>')?"`M_#MS.D]SI^@/'/(@VH9WN+>:98P3ED1W90>,A<X&<#\5XRJ>TQ=
M>:5DZT;+_MVR/U[AI<N581=H2_\`2F:7A[CQIIW_`&%2/RG>O.Q.F!J>5/\`
M1%X;3%4_*I^I#X\&/%6J>QM__22$TLNTP='RYO\`TIFV,TQ=3R4?_24-T_BR
MM_\`KF!^M?I.4_\`(OPWDG^;/S+.=,RQ/2TE_P"DHO*#^7]*]';Y'E[>1,!C
MVQ^&,4MO*P;>5CP[XZ_$1?!7A=M.L)<:[XACGL[,QN!)9VOE[;J^((.,!Q&G
M0[GR/N&NS!T/:U+M>Y3LWZ]$3)V5CTKX:RJG[-_@M6SNFME1>_S+JUXYS^"F
MOR7/$_\`6[,K;1E_[B@C]<R=J/#6`7>/_N21XS\6?#FH>*?#^FZ#I<>Z\O\`
M7]/B4\[88U6Z>>>0CI%%$KN3Z+[U])PM4C2S-SEHHT:G_MMD?/\`$B_X3FO^
MGM/_`-N/=-"T6T\/Z-INC6$:16VF6<%I&J+M!\F-5>0C^^[AG)YR6-?6SDYR
ME)[R=_Z]#X5*VG8T\$#_`/6,8J0%'&/;],4;?(-O*QUOPZUVTU"+QK:6TB.F
M@W%I:7CH22+Q[">YG@*@=8X)+;\78?PU^<<=1MBLK5K.5.;7HZD8K\4_P/T?
M@96PV/ET]I!?-0;?YGR/X[*XL,$<RSD#OM(4`X].:]'+]/:>21Z6/VI^K.E^
M$"-C6WQ\@%BF<C[P^T$C'L"*^DR]6]K_`-N_J?$Y^U_LL>JYW_Z2CVLE4'.%
M`&>>P%>CM\CYS;RL?F!\6_$B>)_B!XAU.!_,M$N4L+-L\?9]/B6V4KP/E9XY
M&_X'7T.&I^RHPCL[7?J]3&3U]#B#IFJ1V4.I_P!GWJV$SLL%\+:86KR1,5=8
M[@)L+JRD$!L@BM>:-^7F5UTOK]PK6\CI-(^)'CO056+2O%.L6\*[2+=KIKF`
M;!M`$%T)$"A1C`6LY4*,OBIQ?RM^5AIM=;6/7M!_:7\4V4:6WB+2]/\`$,`^
M660`6%RZ''!$<3PL<9ZQ`&N:>`IO^')P:VZK_,I3:^1TT?Q(^`WBR5SXG\$_
MV/=29=[L6*L&D;"G-UI$D<S'OEXAT]:S]AC*27LZO,ELK_I+0+Q?2Q\MPV<&
MI:]'863K;VM_JZ6EK(0[+!;W5X(8'*NP8JD;J2&(.%Y.:]&[A"[WC&[^2(/=
M]1_9U^(>B,+SP]J%AJI3F.33KV73;P8_NB<HHZ#I.:XXXZA+W9Q<?577X?Y%
M\C6W0P[SQ1\<_AR(!JU_XAT^V:0V]O\`VL(M1LYGC&\QPS7`G1CL!/R/G&?3
MBE3P=>_+&,FM7RZ/[E85Y1\K;'=:!^U+K=HBQ>(?#]IJFW:#<65P=/E('WB8
MFBEC9B.>-@S64\N@_P"'-QMT:O\`Y#4[=-CVSPY\4-(^)-K)+I=EJ%@^FRJE
MU!>B$@-,FZ,Q20R,)!A6Y(4CTYKX[B6E+#_5J<FGS<TDUY66W0^VX0BF\95[
M<D=M>KW/KWP\ZV/@2SE8*HCT6YN!EB%S*99!D]BWF`?6ORC%+VF8RCWJ)?=9
M?@?HL7R4+_RQ;_,\(T13-XB\/PM\OF:Q9[N,C_1F-T,CTVP'GL<5]))\E'%3
M_DH5FNF].45;SNT?/6O*A'^:M17?_EY%O3M9'L'Q0G5-/LX`=NZYC(7=@CR8
M)=Q*]QN*\_2OGLIC^^J2_EA^;7^1[68.U"$?YI_DG_F>2:&IS</@\")/3H&8
MC/\`P(5^D\.0M'$S\X17RYGO\T?G7$\_>PE/^53E:_?E2T^1T(X]AZ=.E?3;
M?(^4V&D8]?\`#%"T^0+0501Z\?IBC;Y!M\B3R_\`/7I1>WR#]!=BK[?I2V^0
M?H;7AUPFKVL8*J)?-AR?^FD;*`.>N<5X7$M+VF2XS1OV:C-)?W9)_<EN>[PW
M4]EG&#U45)R@[_WHM67GT1Y6X,5S*F21%<%5(!4X20KG&>#D5\A1ERNE+X;.
M+_)GW-2-XU(=XRCY;-':HWRJ>F0#SUP1D5^EQ:<8OND_P/RN2Y92C_*VON=A
MP)4@[L8/;(QCZ4VM&K"6C72WZ%OXDJ&U'2;@.&$VDP;<Y!P)9#GG&<YK\CP4
M73EC*37*Z=>::_"WRL?L&(:G3PE1.ZE1@U]VY\G>(/A#>_$#XBQ:AJ<D]MX3
MM-(M5EGAD3S9KJ.6;=86Z,Q,)8,KO)LP%/&6/'ZAPUBXT,I<(K]ZJT].EFHN
M_P`MK'YUQ)!_VC%]'2A^#DOT/I;2-%TO0;"#3-'L;?3[&W0+%;VT:Q(,``NV
M.7D;&6=B6)Y))KOE*4GS2;;?<\-*WDD=7>HTGP_UY%VJ(+^TD/)!(+VZ@?GB
MOS_B-*&>Y?+^;#R7I:4S]%X1=\KQD=N2NG?UA#\K'PQ.K0WEPK+@QW#@@'/(
MD8]OI7L0?N0[67Y&DU:4UM9L\]U75?'/QR\50Z+:Q2KI=A=?NK*W_P"/'2+,
M2K;R:A>2G:)9_+'WFY8Y6-1G%??THT<'0C-Z2E%:]6[7LC\TJ)^TG'^637W.
MQ]K>!?`.@?#[3#IVB0DRS[&OM1GPUY?2H,*TK``)&N6VQH`JY/&22?,K5IUI
M7GHH[);(:2B=MT]?QX`Q6.WR'^AS'B_Q=I/@K0[K6=8N4@CAC=;6$DB6\O!&
MS0VD"*"6=V7&0,*,L<`5I2I2JS4(*_?R7?Y"ORKT/S<\9>-/$7Q'UZ.]U'=+
M,S"UTO2[19&AM4D<!+:UBR6:1W*[FY9VQGH`/=I4J>'ARQT2U;?EU9DVVS[.
M^"OPFM/!>G6NOZK;LWBJ^M291,%(TB&?G[)`JD@3&,+YDF<Y)08`.?*Q6)=6
M3IQ=J<7IYVZ_Y&D8\J\SZ-\`Y'C2[SQ_Q+[KKQWM\&ORCBM6J5NEJD+?^`GZ
MSPXU_9F$L_AC)?/F9C^'^/&>F_\`87(_\C/7%B?]QJ>5/]$:8?\`WJGY3&^/
M>/%6K#^Z;8?^2<53EVF#I?/_`-*9KB_][G\O_24+IBC[#;\=$_D37Z3E.F`P
M_DG^;/S/.=,RQ/E)?^DHO'"].,?I7H?H>7M\C(UG6K#0-,O-6U2X2TL+")IY
MYI&VJ%7A5'J[,555')9@!UJX0E.4815W+1(+V^1^7?C?Q?J7C;Q#?:UJ$SLL
MDTB6%N2?+LK$2-]GMHDZ*%3;N(&6;)/)KZ"C2C1A&$5:V[[OJ8M_@?J7X?M/
ML/P%^']M]G^RLNF:.[P&/RBLDL<DKLR8&&9G+G(Y+9[U^#YA)SXGS5N7-:K4
M5_)627R2M\C]EP,5#A_+E%<J5.&BTWNW^)BZ8JF[5BH)CCD9"1DJQVJ2OH=K
M,,^A/K7TG#Z7UR?]VE+\XGS/$;:P,5LG5C?_`,!D=('/KC].E?96M\CX8E`S
M_G/2E^@;>5C(\0:Q9^'-%U+6[^1(K73;26YD9SM!*+B.,'^\\A1`!GEA5PBY
MSC".\G9?UY!>R[6.(_9$O[K5?!7Q/UN^+;]4\5WMW+,^0ADDT>*:10QP,)YB
MC'88KX#Q$48YIE-..\*$5;K_`!FEIYV/T?@9-8#'.UE[;3Y4XW^ZYYKXZ($F
MGCTCE/TPT==.7Z*IZK]3T,?HZ?DG^AVWPB1TLM9DVG8UU;*K=B4CD+`?0,OY
MU])@%:-3HKK\CXC/VO:8>/6,9:?-6_([3QMK:>'O"?B'6)'6,V6DWCP,V1FY
M:!X[51@'EKAHP..]>I1ASU*<.[7W=?P/GGHGTL?E,S,S%F)9F)9B>26)R2?<
MFOH]O*QB?IQ\+=`MM/\`AMX4TZZM(F\S2HKRX@GA213/?E[R0NCJ03^_`Y'0
M`=J^?Q$VZ]1IVL[)^FGZ&T5:*0W5_@_\.-:\QKKPKI\$LF[=/IXDT^4,W5A]
MD>-"V3GYE-$<57AM4;2Z/7\PY5VL>1ZM^RUH$_F/HGB/4[!S_JX;ZWM[Z%2.
MBF2/R)`O3D[C75',)KXZ:=NS:_S)Y$NMCQG7_P!GCXB:/(_V"PAU^U5B(YM-
MGA64H/NL]K<2(ZDCLN_ZUU0QU"6[Y'V:_5$\K7R/)M5\.:_X?D$>L:/J>E2@
MDK]LL[BVSM[H\B`-CU4FNF,X37N24DNS1-K>1NZ-\1_'7AY$BTGQ3J]M#&<K
M;O=-<VXSR1]GNO,C`)_V:F5"C+XJ<7YVL_O5AIM=;6-#QE\4O%7CK2M-TKQ#
M+:3QZ7<O=17$%JMM<2RO$8<SF,B-L(6QL1.O.:FEAZ="4I4TX\RM:^@-MZ=C
MS;I^'Z8K<1]>_L^V_E>%]3N>\^M.F-N,""TML?-_$,R'Z8K\\XMG?'4(;<E%
M?C*73IL?HG",.7`UI[<U9K_P&$?\S]$-2;^S_A\L644C1-/MUX)4M<)"&`]"
M?F.3WS7Y727M,S;UTJ2?W-_Y'VU9\F$ET]U+\CQSP;`]UXV\.(H9E@EO;E]H
MZ>59R0IN']TM<`9]<#O7T-=J&79C/:U*,5I_/5@OD[)V/"CKB\O@O^?KD];6
M4*<WMVO9,[CXJ7.ZZLH,@8CGF(P05WE47GIC[PQ[5XV41M&M/S21ZF82_@P_
MEN[?@<7HB;+9S@_-*WXA`%''X&OTS((<F"<K6YYO\-/T/S3B*?-CHPO_``Z<
M5;M>[_R-L+^'_P!:O;V^1X&WR#`&/\XQ[4_T#]!PP/P_I2#886QT/]<8I[?(
M-OD*#]./\CBD!?T8F+5].<`$"\@`!Z?-(JGITP#7G9O!3RK,(7M_L]7;R@W^
MAZ.43]GFF7R2O:O25O627ZG"Z_#]GUS5XSA3'?7``3A<>:S#`_$5^>8:5Z%%
M[>['\C],K+EJU(]I,W[=B]O"P^;,:<^I"@'CZU^FX27/AJ$KWO3CK\D?E>,A
M[/%8B%N7EJ25NVKL?.?Q<^.5KX7^V>&O#&+OQ$A>UO;ID;[+I!>+DQ."!<7R
MEEPH^5"/F)(VUZV%P;J6J5/=I[I=7_DCC<K:+<]RFO;[4_!/PTU34(G74+SP
MM:/=-*7WF1%B!+F7YM[$[CGGY_I7X_5IQH9KG-*#O"&)E;YMOI]WR/UJC-U,
MNRR;7*Y8>*:]$D6]$;;;RJV!MFP,?[BY_E7V?#S?U6K'I&II_P"`K_(^,XEB
MEBZ#6\J2O\I2L;.[/08'OQBO>_0^;V^1N,ID\$>)X\@+&]I+TSDB2,XZ]/D`
MKX3BCW,WRF765.I'[GI^;/T+@UWP.8QZ1J4VO_`;/\D?#NJQF+4[]#U6ZEZ<
M#!8D=?K7J47^ZI_X4=-5<M2HNTF?1_P_\):+X1\/VEMI5NJR7D,5[>W<B1_:
M[N>X03,9I412R*TC!%.0HX'?/U3JSK1@Y:6C&RZ+1;'YQ5BH5:L=N6<E?TDS
MMMOZ?I4[?(S_`$,/Q#K^E^%M(N]<UFX^RZ?8HK32;6=MSL(XXXT0$O(\C*H4
M#J?3I5.$JDE""NWT!Z+M8_-OXD?$75OB'K)O+LM!IMJ\B:3IJNS1VL+$*'8=
M'NI%5"[X]AP*]ZA0CAX67Q/XG_71&+=_D?2'P'^#DVE^3XT\3VOEWY"OH>G2
MA&^RQ21_\?\`<(5)2Y(;]VN04'S'DC'!C,4G^ZIOW5\3].B\NY<(V_0^L`F/
M;'X=.E>=L7L:7@4?\5O,O_4+G'TQY%?G'%VE2IY2I_\`I+/U'A7_`)%E%>=3
M_P!*,72$%KXWL(V;/EZV8RP!&2+AE''/<BO-K/FP%2RM>G?_`,E_0ZZ"Y<7!
M?RU/UL-\?#_BK=7'HUK^EE#4Y=_N=+IO_P"E,TQFF*G\O_24,TYMMC;CD83M
M[$U^E93_`,B_#^2?YL_,\Y_Y&6)\FO\`TE%\,,8ST_I[UZ&WR/+V^1\1_M%_
M$I=2NY/`6EDBTTRZBEUFX!9?/OHD+1V:@-AH83(K-D']X@'\%>O@</RI5I;R
M7NKR[_/\C.3Z=CP'PEIEI/<7>LZHVS1_#T4=_=KM#->7)?&G:7&IZM=7";6/
M\,:2M_#794DTE"/Q3T7DNK^2_&Q*7W(_5;3KZYU+X(>"-1NWWW-W9:1<3/TR
M\BNQP.RC.`.P`%?@F,BH\39K%*RC5JI?)H_9\%_R(,M_Z]4_R9S>D`FZ(](I
M#_X]'7T_#^F,GTM2?_I43Y;B33`P\JT?_29G3B/'MC\,8K[+;Y'P^POW1Z8'
MTSCTHV#8^4_VF_&D5MHUEX+MF_TO49X=1O\`:2/*L;5G,$38XS+<!6P>T/O7
MHY?2]YU>D=%Z_P#`1$W96V/6_P!C])$^#'C$LA5)?$&L-&Q&`X70M/0E?4!E
M(^HK\O\`$'_D?Y<NU"E_Z>J'Z?P0K95B_P#K_/\`]-P/,/'0(O[3VLS^&9#_
M`(5VX#2G/_$=./TJ0\H_J>F?"=&CT2\=AA)+\[#P<[(45O<8-?28!6I2[<VG
MR1\-GK7UFFNL:>J^;L>5_M0>)&LM"T7PU`[*VL7,M[=8R/\`1=/\M8T.."&G
MF!Q_TRKWLOIWG*I_(K+U?_#'@3=DD?(?@[2#K_BKP]HPP!J.KV-LV[&!$]PG
MFD@\<1!^*].K+V=.<MN6+?X:$):I'ZN0P+;PQ01*%C@C2*-5``"1J$4`#@`*
M!Q7SC-MOD2B,_P">V*-OD"T\K#EC`_#^E+8-OD+POL!^'2GL&WR*\T,-RACN
M((9X\$%)HDE0@\$%7!&,>U"]W9VL&WR/-_$7P?\`A[XE5C=>';2RN&&/M>DH
MFG3@C//^CJ$<Y/\`$C5O3Q5:EM-M+H]1.*[6L>%^*/V9M)LK"^U+2/%%Y;1V
M5M<7;P:I:17,8C@C:4KY]J8F7A2,F)J[*>/DW&,J:=VEH_T=R7"W6UCX\Z9[
MX_+BO4V^1F?;7P$MO^*+T]02/M>LWGWEX7=/';C`_B'[O/XD=J_,^*I6S.K_
M`-.Z4%_Y*Y?+>Q^F\*QY<JI_WJE1_BH_H?=GQ";[-X:BME.%DO;&W4*H4%+>
MWED(QV&5!`]J_-LM7-C)2M\,9/[VE^I]3CGRX;EVNTOS_P`CS[X8VWF^+7N]
MH_T#29B&S@H]S<(`-O\`%E;5_ICWKV<PG[/*<0KM>VK48>5HJ<W?M:R/*PT>
M?,L-HOW5*K+S3?)!6^]DGQ*DWZ\L?.([.V7!Z9::5C@9XX`'X5Q94K89]+S?
MX)([,>_W\5_+!?FS.TJ,+90G^]O?ITW2,1^F*_4,HCR9?AEM=-_?)GY;G4N;
M,L3_`'7&*^48HOD[>V,?A^E>C^AY>WR&;F/<#';IC%/;RL&WR`-CH,8_#I1^
M@?H,Y[=O3VHV\K!MY$B@X],?ATI;!M\BY982[M'_`+MS`V!Q]V53_2N?%QYL
M)BH;<U&HOO@T=&#E[/%X67\M6F[>DXLP?',`M_$^J*$50[K,`I&"LJIDX[,3
MDU^6X"7-A*/7ENON?Z'ZSBX\F(GT3::^X^3?B_\`%W6(IO\`A7_A*.]M+Y##
M!J5_;1R+?32.JRQV>F>22ZJR/'OE4!FY5>,D_KV04(SR["UZMFE"R73W6U=W
M]-C\LSE>SS+%1C=>_?[TG^IM_![X&FR=/%7CNT2ZU*79<Z=I-T_G_978F0W>
MI(V5EO&.TB-RP3)+C?PO=BL9?]U1?+%:-K3Y+R/.C&V_W'UAXQ(;0?"SJ0%0
M7T!'0C8\#!0,?=`4#BOR/'0=+.\S5N7F=.:MV<=].Y^HY7-3R;+G?FY%.#WW
M4MODM#F=%;'GJ3@@H<`>H//UZ5]+PY)*.)C?5.+MY:H^<XFB[X2=K*TXW\U9
MV,[QGXST;P-HLVL:Q<+&JJR6=JI4W-]<A"T=O;QD@LQ(&YNBCDG%?54J4ZLE
M""VW?1(^3;Y4<+\!/'_B#XA:#\7KW7)U6"UMM#&GV$"^7:V29U23;&O):1BD
M>^1B6;8O8`#X_C>A3P^-R#V:]Z4JR<NK_A_YNQ]YP5)NAFD;Z+V+M_X'_D>6
MZ^@BUG4$SG]^6],;E5L?@358=WH4]+65ONT/3Q"Y:U1=F?4NA.9-&TA\;=VF
MV1QUQFVCKZ:D_P!W3Z>['\D?G&)7+B:Z_EJ3_P#2F6M4U.PT33[O5=4N8K2P
ML87N+FXE8*D<:#GKU8G"JHY8D`<G%:QBY-1BKMZ)&&WE8_.7XL?%+4?'^L3Q
M0SS0^&+.X;^R;#:8?,1`%6[O8U=A+<,=Q7<?D5\``YS[N&P\</!:?O&M7^B\
MC*4K^26QZ1\!_@\^L7,7BWQ5I[KI%MY4^B6LY\O^T+M)0Z74T/#-91A`5#`+
M*7'50<\^,Q7(O94G[VTGV7;U_(<8]>B/N,87@?*!P!PH`'``'85Y&QH(01^'
MT&,4;?(-OD7?`DBQ^.F5L@R:?<(G&<L$B?GT^5#7YUQ<GSU;?9=-O[K'ZCPK
MIEE#UJ?^E,Q[7CQS;>WB'^5Y7F3_`.1?+_KU_P"VG73_`-[C_P!?5_Z4)X]_
MY&[5_9[4?E9PTLO_`-SI?/\`]*9>,TQ4O*WY(AL/^/.`=/D]AT)K])RG3+\-
MZ/\`-GYIG.F98GRDO_24><_%GQ[;^`_"E[<Q7,<6N7L+VNAP$!Y#=/A&N#'_
M`,\X$9I"6&,JJ\YQ7LX:BZU2*M[D=9>G_!/)D^5=NQ^;3O>:I?,[F:\O[^Y9
MV(#2SW%S<2%B0!DO(\C'@=S7O*T%_+&*^Y(R.U\6S6&F6EAX/TC#)II2Y\07
M0PQO_$9B\JX19%^_:66Z2"(#C+2MSOS65).3=66G-I%=H]/F]V-Z62Z'Z=:1
M')9_`KX>VES%)!<G3-'4PRH4="D+.RNI&4(4C@U^#XQ7XES:2U4:M77YJQ^S
M8.T<ARQ=72IV^29BZ(/]+?\`V86_\>9/\*^FX>C_`+75?\M-Z>LH_P"1\MQ+
M)1P5*-OBJJWRC+_,ZG(]<8'TQCV-?8;?(^(_0IW4\-G;3W5Q(L-O:PR3SRN0
MJ111(7D=B3PJHI.?:FE=I):Z60;>5C\N/'FOS>-/&^LZK`9)TU#4F@TR/!+?
M9(V%K81(F3@F)(S@?Q.3WKZ&C!4:,([<JU]=V8MZ_D?K+\-?#L'A3X/_`-B6
M\:Q-9Z-="Y9,*9+TV`:[E9@`2S3%^3SC`[5^)<85'5XDH2;NN6C9=ESRLK'Z
MQP<E'):EE9^UJW:_PQ/DCQP?^)G`,\"SCP/3,DO0?@*]O`:4I?XG^2*QW\6*
M[17YL]8^&,;Q^&E8C:)+VY=.1RJE$/`Z?,I'/I7TN!5J"_Q.WY'P>=M?7;+[
M,(I_B_U/C/\`:"\2)KWQ`NK6"3?;>'[:/2$QPHN(Y))KS'N)I-A/_3,>E?48
M*G[.@G:SD^;Y;+\CPI/7T+/[.F@2:K\0[34/*W6V@VMS?2N?NI-)"]K;`<<M
MYDI8#_8SVI8Z?)0<=G)I?JP@M?0_0\\8`_\`U5X:^ZQKMY6%!`X^GZ4;?(%H
M!('M_2C;Y!MY#&4?_J]J/PL'Z$>,?A3_`$#;Y`![XQ1M\@V\K'-^,CCPEXE]
MM#U/]+.6KI:5*?E)?F)Z)]+'Y05](8GZ&_L^Z>5T+P/;D2*9KG[40R98![V>
MXR%QRFT`@^AS7Y'Q353QN8RT]U**U[0C'[[_`(GZSPW3]GE>!C9JZ<K/SG)_
M=V/J_P"*$FW2]*C4D&2]N9F7@`&.'RQGW&_C\:^)RF-JU;^[!+\?^`>UCW^[
MIK:\_P`E_P`$POA+$IN]?G&#Y=MI\?W1D$B^9ANQ]T[DX]1^?7G$N7!X:'\U
M6H]_Y(4TKKRYG9G/ET;XNM+^2E3BM/YIS>C_`.W%?Y'->.Y?,\1WIR#Y0MT&
M.P2U5B#_`+0+5>7+EPE+I=R?_DS7Z"QK_P!IGVBHK\$36*^796R]-L$?X94$
M]/K7ZE@8>SP>%CMRTX?DF?E&82Y\=BY='5G;ILVOT+!Q[@CUQQCZ5U;?(X_T
M(RN,>@_'I3V#;Y"=/7'MCM1M\@V^1*%"C\OPI;>5@V\K";MIP.WX8I[!^%A`
M[J000I4Y7V*]/UJ9*\7'NFOT*@^247_*T_N9P_BFZU_4KU[VX\JWG:)8GDA@
M/E2B/Y5?>6<1OMP#@#Z5\`LKEEUZ4Z,W3C)M2O>.K[I)??J?JE''X3,5&I1Q
M$?:62<&[2NE_*W?[KH\J@TB+2/$J^+#IT$^M)"T`OIUDE4HT8BW`*P42B)=@
M?`8+D=#7KX3-,1AZ*P]*HO81U5-I66M_5:Z[VN<..R7"8N;J5:;C5=E[2#:>
MFBONGIIJKGJ>G>.K*8K%?026CG`,J'S(-V0"3@!D'U!QZUZM'-*4K1JQ=-]]
MX_YK\3YK%<.8BDG+#5%7C':+]V=OR;]+>AWVNS6]]X-TNY@DBG2#4[J&.2)P
MZ`/$CD$J<;MVW@XKX[-W#^W*SIR4E4H4I-IIJZ;CI;LD?39+"K#)J4*U-TI4
M:]2*4DT[-)[/S>C/(O$GCK2_A_H]WK.J+)/DQ6]G90NBSWETWW8HR_"J%#.[
M<[50G!)`/O\`"U.5;$5Z45:\%)OLE*WZGC\3I+#86=_AFTEZQO\`A8^.(O\`
MA-OCUXQ2*68!(0TGW2NG:'IC2J#M1!\\F"H&?GE9>3@<?HC]C@J6B_SD_P"O
MN/B5>3[6/T.^&?@+0O`?@KQ7HFDI(RRZ5+=7=S<.&N;RY2%@9I"``JJ40*BC
M:HX[DG\SXTJU*U7)ZC6D:[6BT5^6R^>OW'W?!?+&>8PO9NE!I=='+6WD?+GB
MA!%KM\H)PQA8?5H8V(_.KPC_`'%/I:_YL]G%+EKS^7Y(^E/#]Y!#X5TJ]N72
MW@@TB"6>5V"I#%!;C?([-@!0J$DU]/A[NE226O+%)?*Q^=8U<F+Q*[5)?FV?
M"WQE^,4WCJZ&C:(TUIX8LW.58[9-6N$?*W,ZC[D"[1Y<>3W9N2`OOX7"J@N:
M>M1_^2KLOU."4KZ;)$/P8^$TWCK4QJ>L03P^%K`EI7P\)U.X4X6TMI2F#&KC
M]ZRG(`VC!;(>*Q*H1Y8/]X]O[J[O]`C&_DD?H7#%':PPVT$:PP6\20PQ(-J1
MQ1*$C11V544`>PKQ+_>:[?(D+$=NE+;Y!^@H;&./;Z8HV\@V\BWX/41^/+,]
M-UI<''IB`CC\A7Y_Q=%1=7^]&F_QM^A^F\)2<LOA&UE3G42_!_J9=KQXWM?;
MQ$/_`$LKQY?[A+RH_P#MIWT_]\C_`-?5_P"E$OQ"B\KQ;J7.?,%I)TQC-I&N
M/_':C+7_`+'3Z<KDO_)F:8U6Q4O1?D9MG/#;:6]W=2K#;VD4\LTCLJ+%#`&=
MW9CPJJBDDGTK](R5RE@*"ZIRBOOT/S?/8J&95K:746_5Q1^:_P`4?'$OC_Q7
M<ZPJ-!I\$:6.EV[$$Q6<#,1(Y''FS2-)(<=-X7^&OM,/1]A34.N[?G_P-CP6
M[OT#PK%-X9TJX\?2Q(LT$KZ7X9CF&//U:XC=9M11&&)H+&W$K97(\]X03P11
M4:J25%;;R]%LO5O\+@M->VQI?![P1)X]\9017+$:=I9CU?5G()\Z.*XC,=KN
M`P'GE..?X5D/:IQ5;V%)V^*7NQ7RW^0XJ[]#]4O&\7D^$-`CX^6:(?+T`^SL
M1CCL#7X'SJIG69S6B=2=K^4K?H?L]&#I9-EE-[QIPV\XW/,=$8B[FQ_SP'_H
M8KZ_AW3$5_*G_P"W(^2XFTPF'\JO_MK.FW%>OT^F*^OV^1\5L>&?M`>,8O#O
M@6[TF-P-1\2`Z;;HK('2T)5KV8IG=L\@-$"`?FE%=>"I<]92^S3U^?0F3LCY
M@_9]\,+X@^(%I<W$+/9:!;3:K*<'R_M*;8;*-FQC/G2^8`3R(37H8VI[.@TM
M')\J].I$%KZ'ZH1YMO`&JM$2K/;7Y.<'&Y1$P`QTV"OQ#B.3GQ+",E94U12_
M&7X-GZ]PK!4\A4E=.<ZLGZW4=/DCX=\:,?[8"GHMK;A>V/FD)_4U])@5:C_V
M\_T,<;_&MVBK?B>P^"+F'2O`@U*[/EV]I'J5[(Q(`$,$DK$CZ^61]:^GP,6Z
M-.*WDVE]]CX#.&OKU7^ZHI_^`H_-#5;Z34M4U+4Y3F6_OKN]<GKON9Y)F_(O
M7UT8\D8QVY4E]RL>(?;'[,.C+:>$M6UL_P"NU75GMD.W&+?3XHU`!(S@S32]
M\?)ZUY.82O5C#I%7^\T@K+L?30^7G.?TQBN#]"]OD.R<=0,?AB@/T$RWKC^F
M*-OD&WR$#%>/3Z=J-OD&PX-GT']*-OD&WR%V]NF/Z4MOD&WR.:\9)CPEXE]M
M#U/]+.6M*6E2G_B7YB>B[6/R?"GZ5])MY6,3]1?@A8?99/!]JJRK]DTE'P_#
MHRZ:[8D^7@!WQR!V%?B'$-7VDL?.Z]ZJUIM_$MI\D?M&44_8X3!PLUR4HZ/?
MX;ZGL'Q5F&_2H!\ICAN9",_Q.T*D;?JO7ZUX.4QM[>6VL5]USIQ[TH1_Q/\`
M)(D^$$>-.\3W0#+NU*&!=V-A\NSM,E.!QEG!ZX(-7GGNPR^%_L5)VV>L^7_V
MS0SRK6KC':W+*G#R]V'-\G[^OR/.?$LYNM=U%\D[KR2,9`4[4*0*,#T"_I7=
M@J=J6&I[745][_X)RXJ=IXBITCS/_P`!7_`-U%V(BJ0`JA?3&T`5^I4X\E.$
M%HHQ2^Y)'Y-4ES5)R_FE)_>[CN1WZ=*M:?(C]`WD<=,?IBC;Y!M\AP.?3C^E
M&WR#;Y#6SGKC].E"#80?K^6,4;>5@V\K"XV_A^F*-OD&P$C&"`01@J>1^(-)
MI-6:NNJ_X`TW%IQ;BXZIK1KT[&3=:19W`.(Q"[<[HQM!^J?=/Y"O.Q&582NG
M:FJ,^DH:?>MOU\SVL'G^88-Q3JNO2CIR5-=/*7Q+[VO(Y._\(%@3%&K')^>'
MY'Z<;HSP?P->-6RK&X?6DUB(+HM)6]'^C9]/A>(<NQ-HUT\'.V\M87_Q17YI
M&G874>D^#K[09Q.UY_;"ZE"@A95>$PQ0L@W-\D@:,GG`(/!SQ7SN)P]9YA3J
MRA[)1IN#4M&G=M.S6W30^@ISIU,(XT:D:R<U).+35K6W5]3P[XEZ1_PF^EV^
ME<Z;):WT=XEQ/%YK`+%+$\8C5EVADDSG<>4%?0Y)BO[*Q$J[7MHR@X.,7;JF
MG=WVMMIN>'FN6O'X>-!35&<)J2;C=:)IJUU:]_P/5OA]:^"/"VDP:5H:06$Q
MBA6\EN4$5U?W*($:>XG8L)'9RQ"A\+NPH`KZ-9I1Q<KRJ<LND9:6\ET/C<1D
MN.PE_P!S[6$?M4_>6G=+WE\T>TZ8V_3O$D40+23>'=26$(<EG%O)LVD=]Q7%
M?-<71;PF"J1=HT\3"[OM=-(^BX%E3AF\H55:,H1NI+3E52+DFNUKW5CX`T^Y
MNKNTAGO;F:YNB;B.>2>1I)0\-Q+"J.S$G*)&J@9Z`4L"[X:/3E;7XGZ7XC8/
M"X'BS'T<%0AA\+*GAJE.%.*C!*IAZ<FXQ5DDVV_4YSXH_%.^U'1]-\"Z:ESI
M]GI<2PZQ*)5`U1U1/(B"H-RVR#+%2WS,PR,*,_?9102PU*M*S;C[J[6=OO/P
MC-/<QV(BOY[_`'I/\#B_A?\`#G4OB!KL-O'$\>B64\+ZU?D$1PP9+_9HVXW7
M4RH550<J&WG@<^AB*\:$/[[^%?KZ(\^*^Y'Z3:3I-AH6FV6D:7;I:6%A`EO;
M6\>=J1H.Y.2S$Y+,22Q)).37@RDY2<I:M[FRTZ6L:.2`.VW^E+]`V^0T_G^?
M'I1MY6#850<CV^O%&WR#;RL7O"G'CFP[?Z'<>W2)J_/^,-.;RC3_`#9^E\'Z
M8#M:I/\`)&>L36_CJ&)B,Q^(H\E<X^:[#<<>A%>+?FR^36B]C_[:>C37+C(K
MM57_`*42?$8_\5;?=L0V7MTMUJ,MTP<?67YLVQRMB7Z+\CY#^/?Q$^P:);>"
M-(NF2]O6>?7&A;:8M/(/DV3L.<SL=[`?P1@'AZ_6.%J%\#3JR6D924?7FW^1
M^9\0NV954M/=A_Z2?)^A:1+KNK66EPR+!]IEQ+<29$-G:QJ9;J\G(^[#!;I)
M(QXX0U]5.2IQ<OY=EY[)?/8\)+H:OBS5$U+4H=,TJ:>?0]%BCTG082&4/#$%
M26[2`$[9KVZ\VX8<MF<`D[144H\D>:2M.7O2_P`K_P!U:?(;_+8^^_@[X`A\
M!^%+=)HE&MZO'!>ZM+L(D1VCWPV)R>ENLC*0,#<7/>O&Q5;VU33X(:17Z_,T
MBN5(^BO'HQX6T(=/WL7MTM*_%*.F:YCTM4J?^G&?M+TRO+_^O=+_`--H\JT4
M8NICR`(0/0#$AP,_05]IPXFL17=M%32_\F5CXWB9I8;#KK[1V7I%]#HS@#TQ
MSSD8Q_A7URT^1\5M\C\W_CCXLB\4^/+YK.<SZ;H\46DV1#$Q%K?+7<L8XX:Z
M>09[B-><8KW<'2]E1C=6E+WG^GX&4GKZ'UM^S_X3B\.>`K'4)(%34?$/_$SN
M)"")/LK,PL(B3_"+?;)@8YFKS<;4<ZSC?W:>B]>I<%9=CZHOF>U^'E\V`Q>"
M4#.>$FD">W(R:_'<YE&KQ/-*Z]FZ<7ZPA?[C]?X;@Z7#]#^]SR7HYM?>?#GC
M,G^VW_V8+91[`)N_F37U&"TH+UE_D<F,_COI9(/B7XAET#X)Z381.T5SXANI
M+!=C88V8N+JZNB<`_(R)&AQC_6BOL\FI\RIMK2";_%I'YWF[_P!NQ%NCBONC
M$^)1SQW)P!UY/`KZ/;Y'E'Z@_"SPZ_AGP#X;TN5!'<K9?:[E5!4BXOI'NWW`
MG.Y?."G_`'>@Z5\]B)\]:I+I>R^6GZ&T59+R/0",#H1CG\JQ_0?Z"]O0XQZ8
MQ1M\@V^0F<>O'Z?A1L&PWM]/QHV\K!^@Y01C`Q^G2C;Y!M\B8<=L?IT]J`V.
M)^)<\EKX`\6RPR&*1=#OMK#&1NB*G@@]5)'XUKATO;4ETYD)Z)^1^6EJADN;
M>(#<9)X8PH."2\BJ`/<YQ7T$WR0F]N6+?W(SIQYIPC;XI)6]78_6[X3VO_%1
M6T2*0+;3I57G.P*((5W<\C:Q'ZU^"9O/_9YMOXJB_5_(_<<-'DY8I648V^ZR
M-CXGS^;K_E#`,%M"I`SD,Q9R&'8]_P`:Y,JCRX=O^:3_``T,<:U[:$?Y8+\=
M3J_AA"++P7=73;5^UZCJ5Z?F^4QI)+&A)Z(-D:?3O49\[XS"45=>RP]*-FMG
M/FGI;?X@R96H8NKI[V(JNZ[048+TMR,\=4FYU(/R3)<&3&2Q^:5Y#\QZ\#K7
MOY;3YL7A:=M(RCMI\.OX6/&S*I[/!8NIM[DO/?1?F=:.G3!_/I7Z+M\C\RV^
M0G3\/KQBC8-O*PWV]/Z4;?(-OD.4$8P,8_3%'Z!M\B3`_+CI1MY6#;Y"!,'T
MQ^F*-OD&WR#;]>*-OD&WR%$7OC'Z8]J6WR#\+"A`N/;MUH_0-@RJ\#C'U&,4
M;!M\BM-;PW0VS11L.@)'S`#T8<C\#6-;#4*ZM5I1G;9M:KT:U7WG5AL;BL%*
M^&KRHVULG[K]8N\7\T<Y?>&+6X5O+P2.B2C<H^CCYE_6O'K9)%7EA:KIOI"6
ML?OW7SN?283BFHN6GCJ$:D5O.'NR^<=G\N4X;4?#$UFKR;)854,V2OF1X4$\
M,O(&!WS7DU:.*PO\>BXQ6G,MM/-77Y'T^%Q>!QSC'"8F,JDK6@W:2;T2M*SW
MTTNC7^#WB^RO=>FTVWUB*[AN]+U&WBMGN=A2Y-NSPJL%QM?>60J`HY)[XKR,
MWK2K8#DC4<H4ZD)N.KM9VO;I:^I]/4X3S7(,;#$YED]3"<T6E7Y$Z;3:_P"7
MM/F@[V5DW?4^:K&!K<7,#\2P:EJL,T8R2DJ7\VY<]S@J>/6O:RY_[-'I9NWX
M'?XG.,^):=:G\%?+LOG'T>'BMNGP['GUQ\/?$'BOQXNF6%A=K#?M;S3W[P,M
MM:6G[J.YNC(P566(,/E!R20`.:^^RO&48Y?!>TBYTKKD37-N[76ZO]Q^"YSA
MZE/'5)N$HPJ<K4FFELKI/9V/OCP=X+T/P/H\6CZ';^5"K"2YN),&YO;D*%:Y
MN9%`W2$````!0``,5SU:LZTN:;VV71+LCS4N561U>W'^>F*SV^0]O*PGE_@!
M^/2C;Y!^@X(!^7Y8I;>5@V\A20O;IQZ=/I3V^0;?(7PW*8O'&E$+Q+%+%SD8
M#0R9*^XP*^"XNC?GZ)0@U\I'Z3PA)+`M+>-6=UVT5B.Z8)X^#,=H7Q%`<G@#
M_2$KP8+_`(3K+_GR_P`F>HO=QJZ6J+\R/XC<>++[_KC9C\K=:G+=,)'_`!2_
M,UQO^\OR2_(_-GXW\?$+5.V+:P]O^79:_8^%_P#D3T.EI5/_`$IGYEQ#IFE7
MRC#_`-),M)+?PCX1^6,KXH\76\R,95VR:3X99_+#1*1E)M2:.52QP?(7CB3)
M]JSJ5?\`IW2M\Y__`&OYGB;+S.Y_9\\#'Q-XL76M0L_/T7P^AN"TJ9MY]4.T
M6=N<GYMFYIR!G_5+GAJQQM;V5+DB[3EIYI=7^@X+7R1^@WIQCZ=J\7;Y&NWR
M.I^($J)X<\/Q9P[.C*N",JEJ`QSC'!8?G7X]13_M3,G;2-2HO_)W8_9FTLLR
MY=?94_PIH\ST1,RW/;"K[=':OM^'-)XGTC^;/B>)]*>$\I3_`"1@?%#Q9;>"
MO!FKZFTJI>RVTMCI49.'?4+F-HX2@SD^5DR'T$?-?88>DZM6,;:)W?HCXYOE
M78_.OP-X>;Q9XPT'0F\QDU'4HA=NHWLMJC&>\D)]H(Y#DGK7N5I^RI3GMRK3
MUV1DEJD?J=:V\%E:V]E:Q+#;6D$5M;Q(-J10P(L<:*!V5%45\ZVVV^K>IMMI
MV.[\03?9_AL=RDF2*.,9XQON,J_/;`_6OR;,+3XHQ7*[J,__`$F"37JF?L.1
MIPX?P=UR^YHMM')M/[CX<\6.7URY!&/+2V48XR/(4_GEJ^LP:MAX^K_,\[%O
M]_+R2_)'CGQG\1F]C\(^&XGS%H6DM=7"*<@7>J2><F?]I;183[>97WN34^3"
M0G:SDM/1-GYSFK7U_$VZ2_))?H>5>%-,;6/$V@:4JEOM^KZ?;,%!)$<EU$LI
MP.PBWG\*]2I+DISEMRQ;_#0\]+5(_69#Y:JB@*J@*J]@J@`*/8`8KYLVV^0[
M],?AC%+;RL&WR`#\/Z8I[?(-OD+L_#],4;?(-OD`0#MT_P`BE^@?H/``]OZ8
M[4;?(-OD,8E?PX]*>WE8/T//_BA_R3WQ?S_S`[WCTPE;8?\`C4O*2$]$_(_,
M_P`/0_:->T2W"EO.U;3HMHX)#W<*D`_0FO9Q<O9X3$ROR\M*H[^D&7@X\^+P
ML+7YJM-6_P"WTC]?/@_;&36K^YQ@066P-G!4R2!@`,]_*_2OP'.9*-"G#O*_
MW*WZG[?07O/RM_7X&'X_E,OBG5"#D12Q)QQ_J[>+<OO@L>:TR]<N$I*UKI_F
M[?D<&*=\34_NV2^21Z7HZKIWPRA<%%)T5Y\A"%9[F%9ON]<LTAR>.I[5Q9A+
MVN=..J5.=.FE>]E348Z/MHS?`1]EE=]/?52=[6^.4Y:KOJCQ?3%!OH^Q4,?I
MMB/]6KZ[)(\V84?[JG+[HM(^7SV7)EE;IS.$?_)E_D=8!^G]*^ZV\K'Y]M\A
M0OMC&/TI?H&WE84*!^'Z4;!MY6'`8[8QT[=*-OD&P@&/P_3%&WR`3..F!^'I
M1M\@_0=D8''MQ^E&WR#\`!'0=NW0CZCTHV^0;?(:W3M_^JC;Y!L1'/X+VZ8Q
MQTI[?(-OD(`.PQCG\J-OD'Z"]/;],8HV#8#R""`01C!P<^QS2:5K6NNPTW%I
MQ;BX[-:?D<#XC^''A?Q&!)+9#3=03F'4]*"6-Y$^<A]\2@2D'^^#7G8K*L)B
MEK#V4_YH)+[U:S_K4_0>&?$WBOAB2I4<<\QR]M<^"QSGB,/**^RE.3E3_P"W
M&EY,YG2_A>N@6#V<5R^J$W,UR+V5$CO3Y^TE),LPEPRD[MV3NZ"O'J93B\*F
ML/)5Z2^SM+_P';[G\CW<Z\0<%Q7F%/'XW!0RC$1H4J#A2;G1M2NHN+LI0332
MY6K*WQ:E*71KVTDW6TC*Z9Q@F"9<>G([CL:X%6=.5I*5&<?56_5&;HPK03BX
M5J<EILU;\4:EAXOUC3,07:"[C4C*W.]9@!V64?A]X-TKU*&9UJ:2;5:/GO\`
M?_FF>#B^'\)7;E33PT_[J7+\XNWX-':Z?XTTB\*)*[V<S?P3KF($=A,N1CTR
M%KU*.98>I92;I2[2V^]:??8^<Q.0XW#\TH15>$=G!^];_"]=/*YURNCJK(0R
M$`JRD%2#TP0>E>@FK*VW0\9IQ=FG%QZ;/[A00>G;\,4;?(7Z#&7'MC\#^=/;
MY!^A#H4L:>.-!B\Q!(5F=8RP#E%CD!8+G)4''(]:^(XN_AOI:DO_`$L_1>#:
M=3ZEB*JA)TXUU%RL^52<+I-[)M*Z3&:C_P`CJ_MK\!_*YCKYVGI@4NU%_P#I
M)ZSTQGI47YH?\1^/%=\?^F5I^D"U&6_[I#I9R_,VQO\`O+\DOR/@?QYH":U\
M4M;N+QU@T?0-*L];UF5L<V-I#%_HL2G[UQ<RLD"#UE)Z*:_7>')\F38=+64I
MSC%>;D]?ENS\SX@7_"I6[*,/_24>.:KJ.J>./$[7/DJVH:Q>6]K9V4.1%"&,
M=K964`/W(8HQ'&HX`"YKZ*,8T*=K^[!7;_%MGB;OL?I3\._"4?@KPCH^@J(S
M<VUN)-0FC50)M0G)FN7+``N%D<HI/\,:UX->K[6I*?2^B\EHC6*Y4EV.Z`QC
MBL=O*P_T-OXC';I'ACV5_P#T1#7Y%0_Y&&9^56?_`*7(_9'IE^6_]>8?^D1.
M"T,X><_[*_\`H;XK[3AS2>)\E'\V?%<3Z0POE*?Y(^,OVF?%<6J^)]/\.VDI
M:#P]:R&\"L?+.I7K*S(5!P6BMXXAGJ#*XK]!R^GR4Y3>CF]/1?\`!/C)O6W8
MZ[]F#P8GEZCXXN@"YDETC2U(4[0BQO>W`)Y4Y98ACT>L\PJVY:*Z>\_T7ZC@
MK:]CZ]90/P_"O,_0O;Y'7>,)%C^'MFC9!E6Q1,#JP?)SZ<*:_(JJ;XEQ]M.6
MK5O^1^S98[9%@.G[FFCX=\4-G7;[C&TPI_WQ#&,U]CA%RX>G\_S9Y&*?[^?2
MUOP2/D[Q7-)-XBU9I&9BMTT*E\@B.W588U`/152-5'L!7Z-ERY<#A5M^[C_F
M?FV8O_;L5_U\E^#L>R_LW>'?[4\;RZO(JM!X>LFN,,%;_2KO=;V^`>05`E;(
MZ;11CI\E%0V<W;Y+<Y(+7_"??8&/;^F*\7;RL:[?(F7MQT_7TXHV\@V\K$@X
M]L?ABEMY6!:>5A&X(]OPZ4+3Y!^@!L<=/K[4;?(/T%S@?3M]*/T#;R&G!'IC
M\Z-O*P;>5CS7XMW$=E\.?%LL@<JVDS0`(`2&G9(4)!(^4,XS[5T857KTEV?Y
M">D7Y'YZ?#NT-YXW\,PA0P75;:9E)VC;;MYQ.?4"/./:N[.*GLLLQLKV_=2B
MO^WER_J=N34_:9I@8VO:K&5O\+YOPL?KY\'H`EMJUWA1F6*($??Q''O8?[O[
MP'\Z_!,YE[U&GV3?EJ[?H?M&'5K^1YAXSGW:YKTZ[FV7=[A3PQ$68P!CH?EX
M_"O1P,?W&&AM=1_%_P#!/)Q,K5:\MN5R?W?\,>T:VOV+X>VMME@RZ58PYX#'
M*PQ$OSZ'D>]>.G[7-Z\U:SKU6K;?%)JWW:'H1C[+*Z4=;QHTT^_PQ3_R/%=(
M&;QB/X$D]NK(O(_X#7W7#T+XR4ND*;_%Q1\5Q)/EP%.'\U6/X1D_\CJA^7],
M5]GL?#?H.''MCCTQBD&PP'GC'\J-@'Y[=,?ATHV^0;$6X].F/H/Y4]OD&WE8
M7>![$?A1MY6#;R$#X'IC]*7X6#]`!`]L>F`?;FC8-O(?D8QS_P#JHV\K!^@T
M@?T[#I0M/D'Z"!<>WZ=*-OD&PF#CT^GM3V^0;?(!&>GX_0BC;Y!M\APCQ_P'
M]/I2V^0;?(<,*.W']*>WE8-O*Q7G@MYP4EA23CJ5&1]&X*GZ5A5P]&M'EJTH
MR7FM5Z/=?)G3A\9BL')2P]>=)QZ)NWSCL_FCG;WPY;3H1$%Z?ZN;#J?97QN3
M]:\>ODD5[V$J.G)?9D]/D]U\[GTV#XIFFH8^DJD-/?IJTEZQO9_*QQ6H>%7@
M!*1R0G/!_P!9`<>C`$K^->35H8O"NU:B^5?:BKK[UI]]CZ3#8[+\:E]6Q$5/
M^23Y9+_MUV?W7,>&36]'8/;33QJO:)S+"0.?FBY&..ZBJHXR=)KV55QMTOI]
MST%B<NH5XVKX>,U_-;7_`,"6J.ITSQW(C"/58`RY`\ZV7:R@9Y:)FP>WW2/I
M7KT,U:LJ\;K^:/ZK_*Q\WB^&XVYL'4<6OL5'I\I)77SOZG<6.N:5J"K]ENXF
M8_\`+)R(YACMY<F#^61[UZE+$T*J_=U%?L]']SLSY[$9?C,(VJU"45'[25X_
M^!*Z^^QSKB&+XQ_"^8OL::/Q#:@'"AS]EB=%'JQ)/'M7R?%Z_<4[?R2_"43]
MF\,YSEP7QO14;QIXC+*E^UY5HOR2LD=CJD;Q>-I%<;3_`&W;.!D'Y7N(F4\>
MJD5\S2:>`372DU]RL>2URXSM^\7YH3XD?\C1??\`7*U_2!*G+/\`=(>3E^9I
MC-,5+I9(^!_CMK.GPZI)H6EQSQ7MU);7_B.Y?"K=-!;^3I5I$0<FWAB>>1E(
MP9)0>2HQ^N\+0E_9E*<MHN:@NWO:OU>B/S/B'3,ZJ_NP_P#23IOV;_ANFHWA
M\=ZG&3:Z7<O;Z)&2`LM\B;9[ID*G<D*R[4.1^\!/5*]3'5^1>QCO)>]Z=%_7
M0\:"Z]MC[:X4?3CIZ5Y.WR--OD)NZ`<?ICMWH>B?D-;HZ+XGJ$TWP\JC:%W@
M`<`8ABX%?CF`DY8G'-N[<VV_^WV?M.)BH8;!1BN6,:<4EY<J/()M=LO#.AZU
MKNHR>7:Z9;F9SW<C(BA0=W>5D0#U85^@<,TN=UU%>])PC\M7^!\!Q1)Q>%C]
ME*3MYZ(_,J]N[[Q#K5S=R%Y[_6-2DE(.2SW-]<$J@R3_`!R!0,\#`[5^DQ2I
MP26D8+\$CXT_4+P)X:@\&^%-'\/PJ%-E;*;D@[O,O9R9KN3=CG,[OCV`'05\
M]6J.K4E/N]/1:(V2Y4EV.O##TZ'V_2LMOD/;RL=5\0-D?@C24!5<M8%5R`3F
M+<V!^.3BOR&%WGV8O5VJU[O_`+?:7^1^U8)*.39>DN6U&CIM]A&'X>^%6ARV
M=GXB-K%/JU["ETS7N9X49E"IY,;#9'^[5>2K$'//IGBLXQ$:E3"\SC0IOE2A
MH]-[O=Z^>W0VC@*3M6LG4E9^]M\NWW$7BCX7>'=>B,/B+PIINH(>EPEI$+A,
M<`K=VP6:+@#^(5>!SK&8.2EA,=4HM?9YGR_.$KQ?W'+B\IPN)7+B<)"?GRJ_
M_@2]Y?><CX0^%7A7P%_:@\,Q75J-5D@DN(KNY:Y"&W$JQ1PO(OF)&/-?AF?G
MO7T]'C''2<%CJ<*\8_:@N25M+Z+W6_DCYG%<(X62;PE25"7\LGSQOTW]Y?>S
MKWLY8OX"0O=2"!BO>PW$&68BT?;>PF_LU%R_^3:Q_$^;Q/#V:86[]C[:$>M-
M\W_DNDO_`"4@/R\8((XY&,8KV(3A.*E3DI1>SBTU]Z/&G"=-\LX.$H[QDFFO
MD[6(RQZ`XQP>W3IBKV(V&@;?P]_3BC;Y!M\A<D].,?Y_.C;Y!^@FYAQSZ=N*
M/T#;Y"[BOX?I1:WR#;RL>5_&UO\`BV'BGVM(?TNX*Z,)_O%/R?Z$RTB^ECXG
M^"MG]K\>:?(55ELK>ZNCDE2I6+RT90.K!I!Q]:.):GLLJJQO;VDH1_&[]-$>
MWPS2Y\UI.UU2C.7W*RM]Y^M/PM"0>&;R;'WKVX/'!VK%"A!;ZJ<?6OPO-W?%
M0CVA'\V?KE#2/:S_`,O\CPC76-[>7BH,M>ZBT2HS@;A=7@CVB0D?-AN#GKBO
MH\NA:KA8](<K=ET@KO3Y'SN.G:ABI:)R4DK]Y.R_,][^(DB6WANUMQM7+6D`
M4GYL1JDC;<=<;._O7S.7_O,95G_BE?U;_P`SW<6O982G3VTC&WI_E8\@T%.9
MI#Q@(J]C\Q9B,^G2OT;AR&N)J6VY8K\S\]XGJ66%I><I6]$DOU.C/`[#^7%?
M4+3Y'R/X6(F.<#)&/PSBFM/D&WE8087IU]/3%&WR#8,D]\8'0>U&P;>0#CV_
M^M1M\@V%X_$?AT%&WD"T^0S/'3&/Z4;!M\@'``_GSBC;RL&WR)0"/;V^GM1M
MY6#;RL.`_#],8I;!L+]W'?\`IBC\+!M\A0!]/TQBC;Y`OR%Z=^G&/3%&P"$X
M_P`YQBC]`V\K$+$C\/Y#VQ3_`$`;T[[?T_"C]`_`4`_E_3^M&WE8/T%!XQU[
M<X/Z8HT&G;;1K8R[C2;.X)(C,+G/S1G:,XZE3E3^0KS*^4X2O=\CI3?6#M]\
M7I^"/;P?$&8X-1A[15Z4;)1J*^B[25I+[WZ')ZCX5W@N%68@?>AS',/^`<A_
MUKQZV4XO#1<J,E7A'HE:7W:_@SZ;"\1Y?BY*&(IO"3>B;:</G)6M\U\SC[G0
MKB$GRFW%3D1R`QRC'H>F1^%>?[5TWRU(.G*/1IJWR>J/;5.%2'-2J1JP>UFF
MK>JNBCI%[J+?%+X4174LQ-OK=[%$)AEDCDMHE=0S#)4CCDFN7-JLJV%DISYU
M3I3Y;ZVV>_R/N^#\+2PW"_&[I4E2=3^SG*VB;56MTV6_0^A?$`V^.W[8U73O
M;'SV]>/A_P#D7KRIS_)GPM33&KRG']"+XE1JGB":1<YEMH7;.,`KF,8&.FU1
M2RM_[,E_+)I?F:XY<N)]8K]4?G7\3M&NO$/Q:&B62,USJ3Z1:1[59M@ECC1Y
M6"@_NXT)=CV"FOV+AJ2IY+2F]%&51_=)GYCQ"O\`A4JK^[#_`-)/OSPUX>L/
M">@Z;H&F(4L].@$2;OF>5R3)+,Y[O)*SN?=O:IG-U)RG+>7]+[CRDK))=#8.
M<8]/Z>U3M\@V^1&`00/0@\=J3T3\D-:->5CI_B@Z"RT"+/SJLC[?]D1Q+GZ9
MK\<RY-8C&OISO_TJ1^TXMVP^#750CI_V[$^%?V@_$LMEH5GX8A0A=8O8[ZYF
MR,>1IZYC@`ZY:XDC<GC_`%0]:_4.#::?UNI_(XI+U3_R/SSBIVGA%_=G^:/,
M_@#X+_X2?QG%J-PN=.\,F#4ILJ2);L.?L,.<$?ZV,R$'M%7U^,J^RI<J^*>B
M].O^1\G%:_X3]#NHZ]#Q[8_K7B;?(UV^0*=N!D<<?E1M\@V\K'3?$Q1'X8\/
MJ,X4VXY]K0?X5^/X63EF^9RVO5J_^G6?ME"*AEF`BMHTJ5OE31?URZO--^'^
MC"VGGL[KR-/5)[:3RY875?,#`X(8%5QM(*G."",BN6A"%7,:W-%3@G.\9*Z?
M0O%3E2PT>23A+W;-:-=3YR\0_M#>.?A=<V,GB:TTKQEH&IRS0V<D*_V)KUK]
MG".XN9((GM+H[)``RP19(Y`[_5X'A/+\ZC5CA*E3+\30C&4D_P![1E=M*R;4
MXVMMS2/F\7Q)C<J=-XBG#&4*C:37[NHK6>K2<)>O*CZAT?Q#X<\4Z;I]]<0'
M39K^RM+M;>[94EA^U01S"(SQ$*S)OVDG'(Z5X>-X:SG+7+V45BZ4;^]1N]G;
M6#7,N^E_4]'!<2Y/C[*I-X.KHE&K:*N^TTW'[[%^;PS&XWV%X-G\*R$2(<=A
M-'_\2:\3ZQ.F^2M2<)1W33B__`7J>XJ,*D>:E4C.'1IIK[UH<[>Z/=VQ*W%H
M9$&<2Q!G0@=]RCC\0*]#"9C6PSYL+B)4GV3M]Z>C.#%9;0Q,>3$T(U8KNKV]
M&M5^!@OI\;?ZMS&1QM?GIVSP:^FPO%>+IV6)I0KQTUC[DOPO%_<CYC%<)82>
MN%JSP\ET?OQ\M[27WLIR6<T0/R[@.Z<XQ[8KZ+"<19=BK1E-X:>R52R7_@2O
M'[['SF+X<S'"7<(+$PCUIW;_`/`&E+3RN52K#@_+C@]B,>QKW(3A4BI4YJ47
MLXM-?>KGARISI2<)PE"4=U)-/[G9AGCCC'X8Q5;?(C;R$/IV_P`*-OD&QY1\
M;./ACXJZ#%I%[8_TJ#BNC":8BEY/]&*6D6?*O[/5H)/$&LWA"'[)IL<2YSO5
MKB8\IQC&V(@\^E<'%U3EPF&I:KGJ-^7NQZ_?H?4\'TT\7B:FG[NFDN_O2Z?<
M?J!X/8V7P\:7Y5!74)\O\@($LF%)/;*]17XQCESYDH=G37X(_2X/DI2>W+&3
M/$-,@6]U_0+4[1Y^L6S,'#%2(-]V1\O(.8..W&#UKZ:@_9PQ-7_GQAZTE9V?
MP\J_%GSU=7^KTO\`G]7HPVNK<Z;T](GKWQ7G*6^EVZDKNDN9&7`QB&-$0YZ@
M_/TKYS*(^]6EVLE_7R/<S%V5*.V^GI;_`#.`T-0MK(<'F7'M\L:#C\<U^F\/
M0Y<'4EMS5'^$8H_,^))WQM*'\E)?C*3-@8/&0,9./3'M7N[?(^=_`C*X'7I0
MM/*P;#`-O8<<8Z'';BGL&WR`?@OI[8[4?A8/T`\>WI[8H_0%I\@!(QQT].`>
M.*-OD&WE80*?IVQ]*/T#;Y$@4C%'Z!MY6)!Q[8_#M2#;R$W`>OZ@#%"_(/PL
M'?/I]>/SHV^0+\@!'3].3]*-OD&WE80GI@D?3VHV^0;?(<"?\GH!V%'Z`-*G
MMQ^8QBA:?(-OD1E?7K[<8(I[?(/T%!Z=L?YZ"C]`V\K#>>@R,=C^5&WD&WR#
MGTZ?I^-&P?H*%(/H./;&/PH_0/T&RVMO<+MFB1Q_M#)&#V;J/PK&K0HUERU:
M49I=UJO1[KY'3A\7B<'+FPU:=%K^5Z?-;/YIGFOB_P"'MWJUSI.J^'M?G\/Z
MQH4TUSIUP(S*L<THC'WU8/'CRP,X;ACD&O#Q604JJE["IR*5TX35XV?2^]O6
MY^I\%^)]/A^..P>>9-#.<MS*-*%>,9^RJ+V4I.,UIRMKF>EXZI-21P]YK?Q,
M\/ZK:ZMXUTRZ\1VME=VEY<ZOH31L6AM)8V8W%FL<8,A6-?F*QCGD\5X57*\3
M@J%2C]6_=N,HQG#WDKIK=7:5WUL?H-&AX=\65H5N&^(8Y%CY27^P9HG#GGHT
MJ=9RE%*R<=)5-4M-3USQEXPLO$$EKK&F6=\T-W86\GE31K'+`7#2;)@K-\RJ
MPSMW#WKRLOP<Z%-TJDHQ:E=/RLO0^,S.A.CCJU*ZD\/*5*4H.\6X2<6XOK%V
MT?5'C^AQ:5I?C.]\9W5D]UJ%W8I8(N]0MDB,H>6!60_O6B0(<D<9P1N-?9X'
M,YX/"PP3AS48-R33M*[=W?HUVV/C\RR..-K2Q%.K[.M))-25XZ*RVUCZZ^A[
M;8>)]'OMHCNU@F8[1#<_N7R>PW':W_`6->M1QV&JI*-11E_++W7_`)?<SYC$
M91C\+?FH.<(_;A[T;?+5?-'0@Y'8_3D8]<BNH\RUO*W3_@#`I!&!CMQD9_\`
MK4/1,:T:]4;7Q0&!H/M9R?IY5?CV7:5<9_U\?_I4C]GQ>E+"?]>H_P#I*/SL
M_:+N5;5]`M=K!X;">8L<;2)9510!UR/*/YU^J\&0<</C)WTE4C%+_#'_`()^
M=\4R7M\+"UG&$G]\OTL?07[/_A&;PSX'BN[I-MYXCF35G4C#QVC0(EC&QS_S
MQW2X_P"FY%>QC:JJ5K+:G[OSZ_Y?(^9@K+L>YA".W>N3;Y%#U3IV_3ITHV\K
M!L;GQ65XM*\,Q;CCRW!4$[<I:P*./4<_G7Y!@&I8_,II6O4DU\ZDF?MT5R8'
M`P_EI03^4(HTO'!\CP=HENZ,LCK9@@\;#':9(8&N;`*^-KR3TBY?C(G'.V'I
MQM:[C^"/S\_:0FV6/A"$+R;C5)@W7'EI:)MVX_VL_ATK]2X-C^]Q\NT:2MZN
M;_0_.^)W:&$C_>F_N45^I2\(?M-ZSI5O#8^)=(BUB&%(HHKNQ>/3[I(HU"8>
M$1&&9@H&,>57UM7+XR=Z<N1]GJO\_P`SY-3M\CZ0\)_M!^!=56'[+XCD\/WD
MD@066K;[([R0!F7+VK`G@'S?J*\;&Y)2Q*:Q6#IXF*6[BFTO)Z25O*QVX7,<
M7@FGA<54P[3O:,FE\X_"_FF?0>D>/9'ACDE,.I6TB[HKJUEC&]3T8/&#'(#Z
MC%?%YAP3A:LG+`U7@Y=823G#Y7?-'[V?6X#C7%T(J&.HK%Q6TXVA/YV7*_N1
MT<>K>&-4'^DI';S'"_OE,#@GH?-C^4\]RU?+XGAO/,$W[.E]9IQUYJ+YM%_<
M=I?)1/J,+Q+DN-2YJWU2H].6LN7_`,G5X_?)"2^&(Y1YNG7J,A^XCG<IQV$B
M$Y_(UY'UB=&3IUJ4J<X[IIQ:]8O8]E4H5(J=*<9P>S337RDC`N]#OH"?/LV=
M%/\`K(AYBX'?Y>0/J!7;ALQJ8=WP^)E0E_=DX_ALSCQ&7T:ZY:^'A6BMN:*E
M]SM=&!+I\9R$)C(_A()QCV/2OIL'Q3C*-HXF*Q,%UTA.WJE9_-'S.,X4P=:[
MPLGA9]M9P^YNZ^3^12>QG3&!N`_N\?\`CO%?1X7B3+:^E2<L+)=*B]W_`,"C
M=??8^;Q7#698;^'!8F*ZTWK_`.`RL_NN>%_M!H\7PQU@892;O35(Y7@W:9!]
MN.]?2Y;6I5ZL)T:D:L+.SBTUMY7/!KT:N';IUJ4J4X_9E%I_<TCP?]G6V`M_
M$]UA0WG:;`IQAP%CNI",_P!TEEX]5KQ^,)VG@:>R4:DK=-XK[U8^PX-A:&.J
M:?%2CYZ*;^X_1^<-IWPQAC)9"=.B"[U.2;J4$KC'I+P?H:_(U:IFK[*;V_NK
M_@'WM1\F%GT]U+[VD>8>!(!<^,=(7[I@BO;G;@'(6-(!G/3#7`Y`]N,U[F)F
MJ67X]Z+FIPIJ_P#>J1>GG:+/(I0<L9@8ZVC4E-V_N4Y6OY7:.L^*LH;4M-B!
MYCM)7(SWEG4#Y>W"=>^?:O+RA6I57_>7X+_@GH9@[5*:[)_G;]#E=(.RS7C&
MZ21L=,`,5'Z+7Z?D<>3+Z7]Z4W_Y,U^A^89_*^955_)&$?\`R5/]32+#Z8KU
MOT/%%#`>O`_(4_T#;Y"_+_\`6Y[>]&WE8-AI7'3MG\,4;?(!P3UX'YX_PI;>
M5@V^0X*H_P#K?I1MY6#;RL&-OMC\,4!M\AA;'?`].F,4]OD&WR&$@D\D8],]
MO84;?(-@'MV_3THV^0;?(=CWSCTR/H*-OD'X6&@$=\?_`%O>C]`_03)7U_PQ
M_2C;Y!M\AP)]<?IBC;Y!M\A_([].WI@8HV^0;?(",?Y]*-OD`;?^`X_I1L&W
MR%V8^@_3%+8%I\A1Q[8_#ITH_0!'=4P.<XX55+$X]@,UA5Q%*@XQES2G+X80
MA*<GTO:"=EYNR75G)B,;0PCA3J<\JD_AITZ<ZM1ZVORTXR:CWE*T5;5Z,0MC
M\.G;'X5NON.M;+H1DCOVXXR?IP*>WR#;Y`VT\8^4C#*1D8]"#[4K:6&FXM-/
ME<=FM+6_(S9]'L9\X3R')^]$-O3_`&/NG\A7FU\JP=>]J?LI[\T-/P^'\#VL
M)Q!F6$:3J^WIQTY:NO\`Y,K2T];>1RFH^$P06CB6<$$[HQY4PQT.,X?\,_2O
M'KY3B\/K0E[>"Z;27R;_`"9]-@^(L!B?=Q4?JE3NVW!_]O):?]O+YG&W6@S0
M$B)FW+SY4J^7(,>YP,_E7G^TE3ER58.G*.Z::_!ZGN1A"K!3H5(U(/9IIK[U
M="VNN:[I!6/SYA&ORB"Y!DA('9=W('^ZPKNH8^O2M[.KS1C]EZK\=5^!Y>*R
MC!8B_M,.H3?VH^[*_P`M'\[G::7XZ@GD2&_@-JS%%6:%FDC+DA?F0C=&O3NU
M>K2S:#35:'L[+XE=K[MU^)\[B>&ZM*TL+4]M9_!*T9?)WLW]QZQ\41M;05Z$
M6DHQZ$>37YGEK3GBY+:51M>C;L?H6-BX0PL6N5QII-=FDDSX,^*'AB?Q?\3?
M!OAZ#<OV^RQ.X_Y8VD-Q--=RGTVP1R'ZXK]7X3J*CEV,GMRU=/7E21^;\3K_
M`&S#K;]W_P"W,^U+2TALK6VL[=1'!:P0VT"`8"0V\:Q1J!Z!$`_"NUMMM]7J
M?/+3Y%D?+D`<?SQ@?E2_0/T#&,`?IGZ"C9=K#MT_`T_BT\FSPQ#T58KD[<8.
MY8[11[Y&XBOR#++>WS"2_GT?ES39^W23CAL)':U..GGRQ-;XGR"/2=%@VD$B
M-QVQLM45@1ZY;]*Y\JC^^KRZ*_\`Z5_P#',':G1CY_DC\[/VDYF\WPC;8`5+
M?5)MW(;<TMK&1Z8P@_.OU?@R*4<?/K>E&WHIO]3\ZXGE[V$ALDIO_P!)7Z&Y
M%^S-9ZKX<T;4=-UZ[T_5;O1K*[N[6]MH[FT-Y<6L<SHCQ-');H'?;SYN,?A7
MTOU]PJ2BX)QC)I-.SLG;^MCYCDT1X;XD^$'Q`\+F>2^\/W=Q96X+-J&F@7UI
MY8&?,)MRSQ*._F(N*ZZ>*H5+6FD^ST?XD.+738Q=!\?>-/"G[K1/$&IZ?$AV
M_8S+YMJNUBQ4V=TLD2'=G.$!Y/K5SHTJGQ03\]G]ZU!-QV=K'O7AS]J+6;;R
M8/$VA6FH1J422]TZ5[*Y"#"O(UM()(I9.IPK0CMQ7'/+H?\`+N;C;9/5??H4
MIVZ'Z#?"OQCI'BWX<W'B;0YI3:?;-0B5KB%HIK:>T@@\V-T<'E"P;*[E.?K7
MXUQI1Y,\A1E%<RH4KVZWG.SNO*R/U+@^<XY3.7-:/MJEM=DHP3T>VMV>?6WQ
M5\>Z5K&E6,VD6/BK1+^]^RW-Y%OT_5M(C9^+JX5#)!?6ZKN&4A@887<3DDQA
M^'\#COW=/$3P6)M[L6O:4IOLMI1?764EVL=5?/,5@H.K5H1Q5".[B_9U(KI?
M>,NVR>Q[='J7AC50#.(;:9A@^:#$P8^DBX!Y[Y->?BN'\[P+?+0E7I1VE2M-
M677DUDM.ECIPG$.2XV,?]HCAZKM[E7]V[]E+2+];B3^%HW7S+&Z+#JJR8D0C
MV=.?T->4L5*$N2K3Y7'=:IKUBSUW0C**E3FI)[;-?*2T.)\0>#X-4LIM-U[1
MH-4TV5AYL%Q`MU;.4.Y&*\[2",@G!!%>E@\RK862G@\5.A-?R2<'\UHF<.)R
M^AB(\N)PT*L5MS14ON>Z/`+?P7H7@S6M9L/#MBMA8WLMC<FU1YI%2=K?#B-I
MW9ECY&$SA><=:^DGF6*S"AAZF,J^UJ45.*DTE[J>E^5)-]W:[.#!Y?A\!/$0
MPM/V5.I*,G%-NSY>EV[+LNA]1>.HVLO!,-MEEVC3K8*>2`FQMK'L?W1Y]O>O
MD,`^?'.?^-_I^IZ>)]W#M;:Q7W/_`(!Y5\-`9?B%:`;,6OAO6)Y?FPZEK[14
MB^3/*-MEY]4KV,S?)E=5;<]>C';32%63UZ-:'#@U?'4O[E&J]]5>5*.WI<T_
MB5<++XAV`@>1:6\>`"""7FE()/7@CI7-E<>7#7VYI/\`1?H;8]WQ%OY8I?K^
MIGV"^79VRD?\LP>?]K+=?QK]4RZ'LL#AH[6@G;UU_4_*,TG[3,,5/2W.TK?W
M?=_0N8`]L5V[?(X/T&GCU!'04;!MY6`''^>F*-OD&WR'@_Y^E+;Y!M\B;(Z=
ME(]J-@V\K`1CCCU[#@"C;Y!L,;@<<=O3Z8H6GR#;Y$6T]OX>3VP![4]@V^0<
M=`!S^&,"C8-@QM'T'UQ^%&WD&P9V^P_EBC]`$)Y`Z>X&,X].:-@V\K#2.G']
M,4;?(-B11]1_3%&WR#8D`Q[=J6WR#;Y#P,>V/H*-O*P;#"<GTQC]/:A:?(!X
M..W3CTZ4;!M\A-P`'\/UXZ?_`%J/T#;RL!7`'\/3WX/3GUHV^0;$+#:/S]NG
M3FAMI.RNULMOQZ"DW&+Y5S.*T5[7MLK]/4C&],9VG/W0!C'U)/45E35?FDZK
M@H_9C&+NETYI.3N_2*1A16*4ZCKRI^S;_=PA&7-%=.><I-2??EA%>H\<^WTX
MZ=L5MMY6.C;Y`.#QP`?ITHV#]`.1]!CMT_"C8-BO/;P7"%)(E8,-N[:`PR/X
M6ZJ1V(K*K0HUHN-6G&:\TK_)[KY,Z*&*Q&%DIT*TZ3B[KEDTOFMG\T8-QX<B
M=2(),CH(YU#H<#INQG/N0:\2OD4+N6&JN#Z1ELO)-:KYW/I\)Q74CRT\;AU4
MC'1SAI+U<7[K^31R5YX9-K+',\3P*LBMNBVR0G:P;&,_+T]OI7DU\-C,)%JK
M2]W923NOO7ZI'TF$S#+\<U]6K6FM7"2Y9?<]_DV>B^/O&%AK,.EW.GV]TSVD
M,J3P2(JE&)CVY=6(92%)RN?<5\WEV!JX=U85)12DU9I]K].GS/7QLU6]FX)V
MBFFNQX;:W4-OXK@\62VBSWMKID^DP0E]J0P7$R322J2A87&%*;N!M=ACFOLL
MOQL\!0EAX14Z<YJ<KZ.Z5E9K2WE9^I\MF63TL?*%1U94JE./*FDG&U[ZK1[]
MF>NZ=XPT:]*1M*]I*VT>7<KM7<>RRJ2N,^I6O9I9AAJMES.G+M+3\5I^1\MB
M<CQ^&NU!5X1OK!W=EWB[/[KG5*P(!!!!Y!!!!'8@CBNY>7R/(:<=+6:Z"J5+
MC&1M(ZC&>>GTQ2EI%^C_`"''24>EFOS.;_:"\6S^&M2^'T$5E%=KJEQ=6SAY
M6@>(O/8QJR,%8?Q`\C\17X[E6GUSSFE_Z4?U%PYPO2XBPN:5*F+GA)93A%B(
M<L%-3M&;<9)N+6D-&GI?9GHGQ5E4Q:5%R&59G''&T"-1SZYJ<H5O;/T7XMGP
M68O2BNUW^1\!?&339_$OQ`\">&XEXNHP@91EU2YO5\]CDXVI%"3V[U^L<)<M
M+!8ZKL_:)6Z>['3\S\WXEDWB<-3Z1@VOF_\`@'VE%$MO%'#&-J0Q)$@X&$C4
M*H`'3@5W'@;>5AW`X(_`]#CU_"C;Y!M\CA/$_P`-?!?BR.0:QH=D9VW$7UK$
MEI?H[#&[[3"H9R`!_K-XX'%;4Z]6E;EF[+H]5]S$XKM:Q\Y^(OV6Y5#R^%?$
M(D(#LMEK,7EGN4C2]M5(Z8&6A'J37=3S!;5(6MUC_D_\R.3L['U]\#O"VK>!
M/@1/H^L6L=OJ:WOB2\FC2=+B)UGF$4$B21,1L:"&/C@\<@&OR#C"K'$<3-PE
M>,88:*Z6LN9K[VS]3X6C[+(D[6;E7E]S:_)'B?Q(\3:EX3\*WFN:0Z1W]M+:
M)`[J'1&EN55BT;`AQL!!!]>HKVN':,:V:8:$]H\\K>D7H>;G<W3RVO9?%RQ^
M^2/-/#G[4TJ^7#XJ\.HR@*K7NBRE6&,`LUE=L0>Y^6=?85^BSRY?\NIVMTE_
MFO\`(_/U.W38^C_!/QE\*>))%C\.>(S!>?-C3KSS+&Z.T`L!;SX288QS&7Z5
MXF/R7#XB+CC,'"JOYN577I->\OO._"9GC<%)2PN*J4>7[*D^7YQ?NO[CZ.\+
MZ_>:O++:W44+""V,IN$!5CM95&X9(Y#'ICITK\SXEX?PF4T:>)PM6:56KR*E
M.S27*Y>Z]'I:VM]]S]%X;XAQ>9U:F&Q-*#=&GS>TA=-OFC%<T;N.M[Z6VV/(
M_'R+<>-H;5(U7C3("`0-YD<-DD`8/[T#G/2N7+?<R^4K[<[]++_@'T->WMK)
M6M;R/0OBHPBT6SA&[Y[V$<'`'EP2D!AGW&*\[*E^_F_Y8/\`%HRQCM1BMKR_
M),\T^$#I/X]\4GY-VE^&=)@VF+#!M2U&]D.)2>4*V<>5'<#/05ZF<KDRS";I
M5<15>_\`S[IP6W=<[U./+7?'UU_SZHTUM_/.3W_[<6A3\93FX\2ZI]["W/D+
MN[")%C`&/X<YQ]:K+X6P^'AMS6_%_P#!)QD[5:\OY+_^2K_@&G$H2-$``VJJ
MXZ`84#@?A7ZK3C[.G3BM%&*6GDK'Y)5ESU*D_P":4GKYML<!QTX'X5>WR,QN
M<>^.W\L4`(.,?RZ=/;TH_0-OD/7/L,?ICT]Z/PL'Z$I(QP>GT-&WR#]!J\=,
M+SG'`Y''3UI;?(-AQ''N/Z4;!M\AA3'7]/0],T;?(-OD-"XQV_+CTI_H`'O[
M<$<#I1M\@_03&#P,8_#IZ4;?(/PL&UO<8.>PZ>PHV^0;?(>$_#'IZ"C;Y!M\
MAX&/0?ITI;?(-@W*IQW';I@T;!M\AF\G`Z8],=/>G:WR#8?E1[8^@Z=`:6WR
M#;Y"!L?49';%/;Y!M\A"PX'Z<'%+\+!M\APP,<G@]!VQ_*C;RL'Z`>?PX'([
M>_M1L&WD,V@9]CC'7'3M3V^0;#<;<8^AQC^E&WR#;Y"D'M\H'`Z=J-O*P;?(
M0+Z=,8^N*/T#;Y#A&1[>@X&,>WK2V^0;?(>J8Q_7D\=*`V\K"E5QM.#CJ#@C
MCM@T-)JS5UV&FXM.+<6MFM#(NM*L9R3Y7E/P-T.$QCN4'R_I7G5\JP=>[]G[
M.7>'N_A\/X'LX3/\RP:C%5O;TXOX:JYOES?$OOT.6OO"Y?<?)CG4'(9,1SC'
M3.,9./<UXM;*,90;=!JM".RO[W_@+T^YGU.%XDR_$J,<3%X:H]VU>%_*2U2]
M4CC;OP_+$Q$)/&?W4XV.,=`&Q@_CBN#VDJ;Y:L'3DNZ:_!GM1C3JQYZ%6-2#
MV:DFOO16M]0UK1G`AGN8%4_ZISO@/']QLH1]*ZZ.+JTK>RJM)=+W7W/0X<3E
MN&Q":Q&'BW_,E:7RDK,[71/')DN;6#4[8'=-$GG6P&"S2*HWQ.W0YY(/X5Z*
MS9^QJ1JQLU"5I1[V=M+Z?(\"KPVHU:<\+4TC.+<*G9-7M)+7T:^96_:@D:3Q
MI\(K.%=P.HB7;@<N=5TR(*,]@%;@^HK\XRG^#B7WE^47_F?U#X?J%/)N,:WP
MRI8#E3Z<KHXE[>L4>U_%ED%[8PCAUMYY",8`5Y0%P?\`@!JLH35.H^G-%+Y+
M_@GXIF32E279,^6].TK^U?C=%=3(KP>'/!T=U!E1^[N;ZY,"-GNVUIB,]-O%
M?J>06IY1/ET=6O)/TBE]Q^:<0-O'PCTA35OFW<^A-N!VX]<5Z!XFPTK^7'IQ
MCMQ3V^0;?(`OX8^@Z?A1M\@V\K#PF!Z8'%+8-O(]!OS]E^'<FXG#64Y7;V,E
MVP4'Z$@&ORC.9<_$F(LK<LZ:_P#`:<;_`):'ZMD<>3A^AYPJ-6_O5)6_,^8=
M=\):3XUAAT'66NUL9I_M)%G*()6>UAE9`9"&"J"^<%6!*@8KZSAN<J6-E4@E
M>%*6_G**/GN(6E@(QVYJL4ODI/\`0^>_%7[,>O6DK3>$M2MM4M,,PM=2E6RO
MD(+%4618_)F^7`R3%SVQ7Z%2S"#5JD7%KJM5_FCX9PML>`ZWX0\5>%)S'K>B
M:EICQD;9W@?[.2<[3'>1;HF/!^ZY/6NV%6G47N24O+_@;DV:\K'V_P#L1ZOK
M>H:CXZBU#4]3O=-TW1M*BM+>YNI9[6WFNKNZRL2RLWENR0<!2!@-QZ?FGB3R
M0PN60C&,92K59.RL_=A%?<N8^[X%BWB<=/7W84XWZ:R;_P#;3W;4O]/^).P!
M<?V_;0XW94I;31(?F'?$1X]>*^-H_NLK73]RW]Z?^9]W/6N_*7Y':?%R8>?I
M=LF.!+,?FY!4(@ROIUYKARB.E:7HE^/4PQSM[*/:[_0Y?X(6[C4_B%J3B?;+
MJFBZ:AD5?)"6&F+,X@(R=IDNV#9Z'L.:ZN())8?*J.EXPK5';?WZG*K_`"AI
MY&.3Q?UC'U-4N:G!7V]RFGI\YZGC^O?$?PC9?$:Z\*7VK00ZI-J"R/(K++IL
M,U]);W=I8RZC$S0QWC6MU&6C+8A=)+>=HKE##7Z#DW`N?5LLP6;QH4UAE&C5
MA1]HGB*M%QIS56G",90Y>63?).<*KY6HTVW!2^"S?C?(L/C\9E#KS^L_OJ4J
MOLVL/2K+GC[*I.3C+FYDES0A*DN9<U1)3Y?7=H[=CQCV'7Z5[NWE8^9V#:<8
M]#@4;?(-OD)M`XZ8/;CI1M\@V^0X)^'Z&C;Y!M\AX0+[`?ATI;>5@V\K$&,?
MA@?3'>GL&PH.!UP%ZD\``=3GT%.,92E&$8N4I-*,4KMMNR22U;;T26K8FU"+
ME)J,8IMMNR26[;>R2ZO8X;6/BC\.?#P@_M7QMH$9N!<E4T^[;Q!<0R6QF1H+
MZS\.17]QILSRP%$6[A@!WQN2(G#U[.&X=S?$\O+@Y482^U6:I6MWC*U3R5H/
MH]M3RL1GF586ZEBXSDOLT[U']\$XKYR7WAX#^)7AOXC+K#>&DU<)X>?3XM1F
MU2TLK&&275)=7^Q'3%AU*XN+JV:VTEY'DGM[1HVF6,QGAG>:9%B<HHX>K7J0
MJ>WE*+5.[4'%)Q5Y*+DY+F>D4ERO5W5S+<XPV95*].A"</8*+3FDG)-M-I1<
MK*+2W=WS+169WP`/3L:\/;Y'K;?(`OZ?CBC;Y!^@NT#J>1V'/?O1M\@V^0[I
MP.`#].E`;"$XQVV_2@/T(BV#],8QS3V#;Y#00">Q_+..*/T#8"1Q_#CTXQ0M
M/D&WR,^_U?1=(\K^V-;T71$N!/\`9YM;UC3=&AF:VA:>:.&XU.Y@CDF$:\1J
MQ=F944%G56Z\+@,;C'_LN%J5TG9N,&X)I7LY_#%V[M;KNCGKXS"X1+ZSB*=#
M2Z4YI-K;2-^9_)/;R/(=<_:%^&&C&V%MJU_XADD>5+J'0-+N&:P,4LD7[Z?6
MO[.M;D.J"1&LKBY1EE3+J=P7WL/PCFM51=7V6%3>JG-RFE>S:C3C.+=M4G-=
MFUK;Q*_%&646U3]IB&EHX0M&_2[J.#M?2ZC+R3Z^Y7$?V:>:`/'*8))(?-B+
M&*0Q.4WQ,RJQC;;D$JIP1D#I7S-6G*C5J4I6YJ4I0=MKQ;B[72TNM#Z&$U.$
M)Q^&45)>C5U^!$"1WQC''3I_A4;?(K;Y$@_D<_E2V\@V^0H7'?I[_2GMY!M\
MA>F.V!VXQ@FEL&PN,\=._H1BC;Y!M\A<;1Q]!S1MY6#;Y%NVLKZ[61[6SN;E
M(#&)6MK>698?,W>6)&B1A&6\M\;L9V-CH<:TZ-:K?V5*=7EM?DC*5NU[)VO9
MV]")5(4[<\XPOMS-+\[;$-Q;SVDS6]S!-;3KM+03Q/!,@=5D0M'(H9=T;*XR
M.0P(X-1*$Z4G"I%PE'>,DTUI=73LUI8J,HR2<9*4>C337;H5#Q[8/\J6WR'M
MY"!@.,9YZ=.G]*-OD&P9R<=,<8/;%&WR#]".6""==DL2NO3W&>ZMU7\*QJT*
M->/)5IJ2\UJO1[KY'3AL7B<'-3P]65&2:V>FG=;/YF'=>'X75A#)M4C'ES#>
MA]MP&1^1KQ:^10;OAJKIM;1EJOO6J_$^FPG%=6%H8V@JJZRI^[+_`,!?NOY.
M)YIXHMCX4@AUA-%O]3%O?VIEMM-9B6BWEWD4^1+L"A`.5`RU>-B<-C<-&<*E
M)M6:4TFXZJU[JWXV/T'A/#Y3Q1F%/!+-Z&52E3G4C+$RC!<\+6IM2G&SET:;
MVT3V.5^(GQ4T#XE^.OA/?:7;W=@-*U>R@U2VU,1QM:R2ZW8.0TBL4>(1JYWY
M7H<@8KYO"X2>$HXBFY*7-S.+C=?8:6CV=UMJ?T!DO#>8\.Y!QA'%JG5^LX2U
M&5&7M(58QHU[RB])?;6CBNFY]3?%B]M3JEM()XC&NGH=X=2A5I)-I5@<-]T]
M,U.40DJ,ERM-RVZ[+IT/YSS'^+3751V^;_R/$_"UWIUGXH\1:O>780ZI;:18
MV)>/8D5MIT<WF*\@[O<W#L,\;0.>P_0\JQ="A@Z6%G^[G&4Y.3^%N35M>EDD
MNA\+G.5XRMB'BJ455ARQBHQ^./*NUM;OLV>NQ21S('ADCE0@%7C=67';YER*
M]J,HR2<6I+HT[_D?+RA.G+EG%PE'=233^YDF`.^.WIBGMY6)V^0N,<<Y`SZ8
MQ_6C8/T%'&.W^/M1M\@V^1WOBHBU\!Q1`>7FTM%*G@_O9T9A@]SDGBOR'$R]
MKG^+G?F7MIV?^%67W6L?KN!A['(L-"W+^YAIYMW?WWN>'Z./].'[S:%MYCY1
M&2X#VZ[L]MA;'OO]J^TX>C^_KRM\--*_:\OUM^!\EQ'*V&P\=KU&[>D7^5_Q
M.K#$=.WYC'I7U>WR/C_T(IH(IXS#<Q13Q,,/'+&CQO[,C@J?QH3:VT:#]#CO
MV7M+M[;Q'\;+VTL?L-H_C"STJUCB`2T2.PDOW:.%%4!2IFW$#H)%%?#>(=5M
MY-1<E)PHU:C77WG!)OR?+IZ,_0.!:?+#'U;-7G3BGT]U3?X7.T\,(;WXBE_D
M`75=2N,'E2$EG8;.O.2"#7SN)?L\L2_Z=TX_@C["&M9^3E^IK_%:;S?$4,0*
MCR;"/@<$%Y9NI_X""/K6&4QMAY/;FF_P2.7&O]]%?RQ7ZG@NM_&C3_A#\.M<
MAT>[MV^(GBC7M9N-&LU2'44TZ&*[;23X@U*WGW00Q1Q6<OV>WG2437,:!H);
M=+@I^F\+\#8CB3-<#F>80=/(<LA0M&<%?&U8/VKH0C--2PZE+EQ%1IJ2YJ%/
MWW.=#\XXJXUH<.Y?C,NP$U+.\?*JKPD_]CIS_=^WE*+3C7Y5?#TTTXRY:U1<
MG)&K^?%Q9ZW>V=WXGNXKVZM9]4-M=ZS<L\OVC5KI);R19;B5B\]PRK))(_S8
M+KO(,J[_`.A*57!8>I3RRC.C1JT:$9T\+!PA*GAX-4HRA1C9QHQ:5.+45!-<
MJVL?@%2EC:U.IF56%:K1J5G"IB9J<HSQ$TZLHRK2NI5I*]22<G-I\SWN?H_\
M&_&@\;^`])O[F]-WKVF^9H_B'SI5:[>_LL?9]0E$M]<7-RM]ILEE</>S)`LU
MX^H11*1:,:_,>)LN^HYC.I"/+0Q=ZL.RE?\`>QWZ2?,M$E&:2V/T/A_'_7<O
MA&<N:OA;4YWWLOX<OG%6N]7*,F>J`8([`?IBOG=OD>[MY6$X7'^?QHV#;RL.
M[84XHV^0;?(,$`>W`_QHV^0;?(JGGUX^O&.E/;R#8YKQK#-<^"O&-K;LRS7?
MA/Q':1[2RY-SHUY;["5YV,)"I'<,0>M=^4R=/-,NDFXVQ-!-IVT=2*DM.C3:
M:ZIM/0XLRBI9=CHVO?#UK7754Y6?JFDUV:/RCZ?A^E?M:T^1^0['UE^RC<%-
M8\86F2%FTS2[@IG`)M;JYB5B/51>,!_OGUKX[C1?\)^%?;$)?^4ZG^1]9PB[
M8W$K:]&_W5(?YGVP3V'8_EQ7YKM\C[_;Y`,COC^F*-OD&WR%R./8?EBC;Y!M
M\@/''3'/KT_IVHV\K!^A&01GMCZCIT[4?H'Z$>#T')[>V*>WE8%H*IQQCKWZ
M8P*-@V#!`'\/UXZ4;?(-O(^'?VIK'R_%/AG4L_\`'UH$MAMY&#IVHW$Y/X_V
MGC_@-?I7!;_X3<3'^7$R?WTJ2_0_/N+8VQV'EWH17_@-2H_U/EWI^'Z8K[#;
MY'RNWD?KKITOG:?82\EI;*UE)/))D@C<G)[_`#5^(Y@K9ACEM;$5O_3DC]BP
M3_V/"?\`7FE_Z1$N@=.V/J,8S7'^AT[?(E48QQC'?T^E+]`V'CT]`.IXHV#;
MY"G@?R^E&WE8-OD<AXN\=>%_`6GQ:GXGOYK6WEF\J"ULH([S5KW9M:9--L);
MF!+B5(V4DRSV\*EXQ+-%YBD^EEF5XK-*_L</'EC"SJ5)7Y*<>C;6[E9J,5K)
MI[1C*4>#,,QPV6T?:XB6LM(0CK.;7\J?177-)M):7=W%/XA\=?M"^-/$M[M\
M,WVH>#-&@DM9;6#2[WR=::YM`V+V?7;2&"[A9YG=Q;6TD4**(4D^T20"=_TG
M+.&\OR^"YZ<<77NFZE6$7RM6M[.#34$GJGK/76;M%+X#,.(,=C9M4JDL)0C=
M*%.33:_OS5G)M:6TC;[-[M^$75U<WMQ+=WES/=W4[F2>YNII+BXFD;[TDLTK
M,\CGNS,37OI**22Y4MDM#PFVVVVV^K>Y=T?7-:\.WT6I^']7U30M2@8-!J&C
MZA=Z9?0LIRK17=E-%+&P(!!5Q@TI0A-<LXJ4>TDFON94)SI24J<Y0E'9Q;37
MS5FCZ-^&7[0GB6RO;/0O%=K>^+K:]DM=/TZXL8XSXBM[J22VMK9!%%!_Q/P^
MUT\J0I=2370D^TR>7Y$WRN:<+8+$PG5P:C@<1%-I+2A*R5E*"TIJRMS4TDKN
M4HS9]+EG$F+P\X4L5S8NC)I)[UHZ_9EO4>NTVV]$I11]Q#Y0"3GTQT!]\U^8
M_A8_1-@')ZD8/T]^*-@_0\>^._B6?PQ\.=1FL;G4[#4]4O\`2M(TK4=+NGLY
MK&[:[&ISR23Q@2+%)I.EZG!B)XVWSH=VU65OH^%L#3QN9?OJ2JT</2G.4914
MZ;D[4XQFI)Q?Q.<4];PNOA9X'$>,G@\N_=5'2JUZD(1E"3C.*5YR<6FFM(<K
M:Z2MU/@[_A8GQ`'_`#//C'_PIM;_`/DZOTC^RLK7_,MPO_A/1_\`D#X#^T\R
M7_,PQ*M_T_J__)'L'P+^)WB2/X@Z=H^OZ]K>N6/BF$^&H+?5=0U361;ZG?7=
MG/I$MA:RM<&/4)]2M+:P66-498]3F5G6)Y,^1GF386IEF)^IX*A1KTHJI%TZ
M4(2M3:E.*<(<UW!2M%?$[+J>KDF;8F&8X>.*Q=:I1J-TVIU)SBI3TA*TI-:3
MY;OHFV?7'B#X=^$?$WF/J&D6ZW3(R+?6H:UND9LD.7A*B1@W/[P-^M?C>(RO
M!XB[=)0F_M0]U_.VC^:/Z#X=\2.,>&?9T\NSFM+"0:;PU=^WH-*RY5"KS<BL
MK>XXV.&TOX7ZYH-^5&OSZUX>2"9+?3;HRBYM)78,AB+,RD*=Q^1D^]]TUX57
M)<5AKRP\U6CV2M+[GH_D[^1^@9OXG<.<48"G#&<.T\GS[VD.?&4>5T9TXIII
M\JC.+D[?%&25OB/G'XO^(?$7AGQ@VDZ9J=U86T&FV<GV=%B7$DK7$CL^Z(EF
M(*C))X51T`K]GX,R;+<3P[@*V.RK#5<5)UU.57#TY5/=Q%6,>:4X.3M%)*[T
M226EC^8.-\^S3#<2X^EEV<8JC@XQP[IQH8FK"DN;#492Y8PFHJ\G)NR^*]];
MGFUO\3/'MGG[+XJU:UW8W?9YQ!G'3/EHN<5]7#(\FI_P\IP</\.'I+\H(^-J
MY[G5:WMLVQ=7EVY\15E;TYINQI0_&/XG0$%/&6KL5Q_KF@N!QTR)X'!_&K_L
M;*O^A=AU;_IS!?E%&:S;,U_S'U]/^GDG^;-^W_:%^+<'DJWB:"XABFBF:&?P
M_P"&_P!^(B<P37,.DQW0@=2581SQGD$,&567"KP_D]6/++`4XVU3AS4WLUO3
ME%M*^SNKVTT-Z>>YM2=XXV<O*:A-?=*+MMNK/S1[UX*_:@T?5+E;/QMI4'AI
MY/-9=6TK[?>:*C_Z1*D+V$AN=0L8MJP6\;>=J)9Y-TSPQAG7Y?,>#9P4JN65
M7.VOL*K2EU=H5-(OHE&:CU;J/8^BP'%<).-+,*2I=/:TTW'I\5/62ZMN#EKH
MH):GVSX[O+.?P?ITMC=VNHV-W!I;VE_8W,-U975NT2RPW5K<VSR17-O(H!22
M-V5E8%6(()_FB>%Q6#SS'X?&8>>$Q5"M5]I2FK2BV[KR<91DI0DKQG!J<6XR
M3?\`2%#$8?$9+@JV$KQQ.'JTJ7)5@[QDDK/T::<91=I1DG&24DTO(]$!-Q/A
MH]JP`%/^6@9I3M;VCPC`^X'I7V_#T;/%2L]%32?3[3^\^-XEE:&$AMK-^>T4
MCHL8XZ<#U(&.F<5]/M\CY/83/S=,`'&.<#\:/T#;Y%G]GRPCL/#WCK4FC:'^
MU/B/XJNO/9\QS16,[VR.@!(15>*13TR5K\SXZK>TS:A1O?V&%I1M;6+G>37X
MIGZ?P92Y,LG4MR^TK3=^_+:*^ZS1-\*HC<^)[RZR/W5O,_"Y!,MPO0_P\9KS
M,U:AA*<-M4O_``&)]'A_CD^R_-GB?[2/QAL?!?B>]L=&E@O?%:6MB8('AM;V
MTT=V@2X@N=3MKR&:WN#F5)4L9XI%E4CSD\F0>;^C^'/!&*S..&S',Z$L+E5&
M<:L(U86EC=IPC",UKAI1LZE6SC4B_9T7*3G.C^6\?<:X;*57R[+:T<1FM6,J
M4I4YWC@U[T)2G*#TQ,7=4Z5U*$E[2JE%0A5^4_A-\*-<^+>K:AXC\07.IIX/
MT5A-XEU^29FU#5)X(HVB\.Z+=WB2H^KS0^0C7$B3Q:?;NL\L4SFULK_]FXDX
MEROA#+J/-""KS7LL#@J:C!S<$DDHQ5J>'HIKVD[<L%RQC><H0E^/\.<.9EQ9
MF%6TY^PIOVN-QE1N7*I-MWE)_O*]5W4(7;;O*34(RDOL"P\)Z#=:'>>##IR0
M>'+O1;G29;"V>2!8HGV2VUVC*Q\R^M=32VU**2X$ZM>6<,TZ38=9/Q/AS.,P
M_P!8I9S6KSQ&*ES2K2E*RJQE:+IR4;1C!))4X1CR4^2"A!1A%+]GXCRK+X<.
MQR>C0AA\+%PA1C&/\)QO)5(MW;G=N4YRESU'*;G)N<F_F'X?:E=_`GXJZCX3
M\5W!@\/ZVMG87>H^;*VG1VUQ-'<^'_%[VUA<2I,MO;S7,,Z8NIK.+4M4A$+7
MD!AK]US##TN(LGA4PS2FTJM&^\:B34J<K/1[PENE+6SLC\.P%>ID&:SI8A-4
M_P"%4MLX-IPJQONEI)=>5M:-L^\GBD@DDAFC>&6%VCEBE1DDBDC8J\;HP!1U
M8$%2`000:_*'%P;BTXRB[--6::T::>S5M4?I*::33NMTUM;I8C;@#MT]ORI;
M?(>WD`..V,?AT%&P;?(7)[<>WIBC;RL'Z$*KT[`=/;\L4]OD&WR*NH1!]/OX
MST>SND/'9H'7D?C77EVF/P/EB*/_`*<B<V-_W/%K_IS5_P#2)'Y"_P!/Z5^W
MK3Y'X[M\CZ?_`&5V*^,/$*]`?#3<<CD:II^#QZ`G\Z^0XT_Y%N&\L3'_`--5
MCZGA'_D85_+#R_\`3E(^ZL8]/Z$BOS/;Y'Z%^@@/OMQQ^7M1^@"L1VZ>]"T#
M8:F5&!TZX/;'2@-OD.Z#''`_+(XZ4?@'X$>WGTZ>YXZC'TI_H'X6&;<>W/'4
M=.M`;#AR!VV^Q_#O1M\@V^1\<_M7H!)X#F&!OC\31^G^J;0&_P#:IK](X*TP
M.+7:O_[C@?`\7*V*PG_7I_A-_P"9\@U]D?)'ZXZ.O_$HTGCIIMCCK_SZQ=?I
MZ5^(YCIF&/\`+$5O_3LC]AP.F"P?E0I?^FXFJ$]NF/;&*X]O(ZMO*P\#&.W^
M`I;>5@V^0A.T>A'0=,8Z<T?H&WE8R]<URQ\.Z)JOB'53/'I&A6?V[4I;:)9I
MHK<SPVD21I+-%&T\][<VMK"DDT*R3W<$7F*9`:[,#@JN.Q5'"45[]223=M(1
M^U-[:15VUUV5VTCFQ>*I8+#U<35=H44W;JWM&*\Y.R717N]$S\P/B!XVO_'_
M`(GOO$-[&UI#*PATS3/M+W4>E:;%D6UG',T<8ED`S)-*L,"RSRRRK%$'$:?L
M67X"AEN&IX7#QY80UE+[4YNUYR?63M\HI15HQ27Y3C\=6Q^)GB*SLY:1C?W8
M06T(]DOQ;<GJV<YH^C:MX@U"#2=#TV\U74KCS##96%O)<W#I!$\T\OEQ`E((
M8(Y)996PD<<;R2,J(Q'34JTZ$)5*LXTJ<%>4I-1C%+JV[)(YJ5*I5G&E2A*I
M4D[1C%-R;\DKL^GO"_[*VJ7\"S>+?%D'AMG2%TM='T8>*+F$O&K20WAFUC2(
M(YXF+(WV>>ZC)7*R,I!KY6OQCEU*;A1HUJ\8_;24(O3HIOG\O>C'5:*VK^GH
M<)XV<%*M6IX=O[.LY+R?+:-_\,I+S,_Q-^RYXHT\SR^%-<T_Q/;0HAB@O8/^
M$;U:ZD:9(FCAMI;R]L(PB.92T^J0C;$X&7VJ^F%XNRRO4C3JQJX1RVE-1=.]
MTDG*#<E>^[BHI)MR1GB>%LPH1<Z,J>)4?LQ;C/Y1DE%V[*;;V29I_LZ_"W4O
M[>NO&GB+3FL;;P]+=:9I.GZI;!+JZUZ2*6VN[K^S[VSDVV^EP/*!,_V:1+ZX
MM)+1WDT^Y%OEQ1F]*C@%A<-5C.KCHK6$DTL.]YIJZ:J+W(ZZQ<FG[IIPWE56
M>,>*KTG3IX.324XM-UEHE9V:=/XGVDHKO;[2*XXY'?/88]A7YIMY6/T';Y#0
M"">VW_)Y]J-@V^1\9?M5ZVDFH^#O#20A)+&PU+7KFXCNS(MPNKW,.G65K/:)
M,R6\UH=!OY5+QQR,FKY^:-HS7Z1P9AO9X+$8IQY7B*BC%]X4E9/?3WY371Z:
MZ6/@.+<0IXO#X:+TH4W)KM*H]GYJ,(OTEZGR37V1\F3VMU<6-S;7MI-);7=G
M/#=6MQ$Q26WN+>198)HV'*R)(BLI'0J*32:::T>C7EL.+<6FG9Q::?9K;TL?
MKG87UIJ]A8:QI\-U!I^L6%EJ^G17N#=KIVJ6L5]8?:2L<:O,;.>$EEC16)RJ
MA2!7X=C,.\)B\3AM5["K."OHVHR:B]E\22::5FG=:,_8\+66(PU"O'15J<)V
M73FBFU\GHUT:MN7U&/S_`"`XS7-L;['YW_M(<?$^]]M(TC]+=J_6N%M,DPG3
M6M_Z>J'YCQ+IF^(\HTO_`$U`\&_I7T.WR/"V^1[U?_LW_$S2YKBVOK72()[2
M:6WN8O[2\[R9X':.6(RV\#Q,RR*R[ED921D,0<GYC$\89!@Y3C7Q=2#IMQD_
MJV)E%-.S]Z%*4=&NY]/A.#L_QJC]5PU*;DKQB\5A82>EU[LZT9;>1P.O?#+Q
MOX9L)-4U30IETR!W6>^M)[34(;5$EM8%N+U;&XEDTZTDN+VUABFNXX$DEF$2
M,T@91VY7Q%DN<N4,MS"G7J0O>FU.E5LN6\E2JQA4E!<R3G&+A=VYKIHY<VX9
MSW(XQGF>75,/2E9*JG"K2N^9*+JT95*<9OE;4)24[*_+9IG!_P"?RKVMOD>%
MM\CZ:^!GQ6DTFW?X=^(=0O/["OKZ"Y\,;@L]OIFM7%PL5Q8/DK);:;?^<9MR
MM)'#=VX(@7^T;JYB_-_$'A3^U\+#-L#1<LTRVG*+A3A!SQ&';BY0;TG*="TJ
ME&*D[\U6G"G*I5C;]%X!XI_LC$RRG&UE#+,?.+C*<I*&'Q"3C&26L(PK7C3J
MR:23C2G*<84YW^S=!10UR^(MQ6*,,#F7"EV*L,<("V1SU)_'\LX?C:CB'?><
M5;TCO^/X'Z7Q(W[;#1M91A)W]7M\K'0E1GM_A[=:^@V^1\UM\ANT#OT_0`<G
M'Z?A1M\@V^1J_#)4T3X./<;?)>6_\;ZDQE?"N9?$.K".3).$1HE0XXK\HXHE
M[?B;$0O=1>'IZ+91I4[KY.Y^N\+4Y0R7"*,?>GSM+NY5))??9'R;XN_:`7P!
MH_B3P[X6%]!XXU!I-$O);BUN=.G\&O9R2P:D;FWO+=)/[=65I;>*`;3;RQR2
MS%6A2*?]<X2\/'F%?#9KQ!AG#!8:3E1P56#4L1-.RGB(2LXX>+5XTI)/$:.2
M]A[M?\ZX_P".HY,\5D&18VCB<?)*-?'8.O2Q%"A&45+DPN(H2G2J5W&24ZE.
M;^K.].ZQ,9*AXEX.^$.K7B7OBSQ]::E8Z=;6+ZY;Z5?17$6J^*)Y%AOK9;TR
MSP76GZ1>6LKW+7@)N+F,Q+;!%O5OK7[WB3C7`Y+4CEN$MB\TJ))1BTZ.&<G&
M,77DFGS6?/&E!.345SNG&<)R_-N&N"L;G,/[1QG-A,KIMR;DFJV(44W)4(M?
M#=<DJLFHIR?(JLH3C'](8[6+0O@YX6TN""&Q5="T>,VL-G!811W.H`:E?[+*
MTBBAMI)+RZN9G6.-%,DTC8RQK^8\?C\7FO$6,Q6,Q-3%SC5K*,ISE-0IQG-Q
MA3YFU"E%R?)3A:$;OEBD?TA@,#A,KR/#87!X:GA*?LZ;<(0C"\W&*E.?*ES5
M)<JYIRO.35Y-LX;0DS-<OW544>VYG)_117V/#D%S8F>GNJ,5\[M_D?'\33M3
MPE/HW.37HHI?F>6?'GX97?CSP_9ZAX?TZ2]\5:#,_P!DM;."W:\UC3+O8MUI
MJ[;?[3?7<4\<%Q9P>>54O?1PP//?@C]6X5S>&!KRP6(DXX?%RCR2Z0K:15TM
M5&HN6,I:J+C%NT>:2_*^),KEC*$<50C>OA8OFCUG2W:7=PUE%=;R2O*R>C\!
M_&LGC#P%;1W.Z34_"0LO#VJ.L"(HA6WE70+B4PJ%WW&G6,L9DEQ+/-IE[*VX
M[G./%.72P>82Q,(<N'QGOQ:5HQJ)6J0=G\3:]I=I7YVE?EDS3AO'+%8"-"4K
MU\)[DDWJX?\`+N6VR7N6NVG"[MS(]BW$XYQC'J.GH/6OF=CZ';Y#P3QGC&/?
MI[TMOD&WR&[L>V/KQBGM\@V^1+T'3IVX&<>WK2_0%^13O6_T.\'3_1IQCIC]
MT]=F7JV/P/EB*/\`Z<B<V,TP>+\J-7_TB1^0-?MY^.GT]^RPK?\`"7^(6`.U
M?#94GH`6U.P*C/KA&_[Y-?(<9Z9;AO+$Q_\`358^IX1_Y&%?RP\O_3E(^E_%
MWQC\`^#);NQU/6EN]8L7\J?0](@EU#4$E2:XM[B">5`ME97<$UNR2VUW=V\Z
MET/EE6R/D\%PSFN-@JBI1PU-_"Z[<+[[04932TO=Q2::<;H^HQ?$&6X*3INJ
MZ]2.\:*4[>LFXPOY<UUJFD<4?VGOA=YD^++Q]Y2I+]E8^'O#HDE<(Y@6XC_X
M30BV1I`@=D><HK%@LA4*WK2X*Q*B^7'4G-+1.$TK]$Y)R:7GROT/,CQ=A%*S
MPM6,>Z<&[>ETK^7-\SUSPEXT\,^.+2:\\+ZQ;ZHMI"L]_:1B2'4M-C_T&-Y+
M_3;E([FWM5NM0MK47AB-K+.S1P3RE37SN89/C\L?^TT/W:T56'OT^GVDERN[
MLE-1;L[)K4]W`YI@L>O]FJKGCO3E[M1?]NO=><7)>=SJ0<#CC!Z=^!FO,/0V
M\K&!XB\6^&_"%I#?^)]9LM$LYW:*WDNO.DEN&B>VCG-K96<,UW?&`7=L\JVL
M$S1I,KLH4YKOP.68W,)\F$H2J*+M*;]VG#;XINRND[\JO-K51=CCQF88/`04
ML57C3O\`#'><O\,%>372]N5.UVCQR7]I[X91+(JVGC2XG2X>-3;:)H_V&6W5
M4V7$4]UXG@N`S.9!Y4EG'A44[LN53Z2EP5C7']]BZ-)]%%3GIYMJG9^2OZ]O
M`J<6X*+M2PU::767)#[K2E^-O06U_:8^&5U=V]N8_%6G0R#]]?:GHUBMK;."
MP^>/2=9U"YDCVA/FC@9LL1LP,M%7@S,(?P<30JQ2^TYPE?71+DFK;:N2]-+N
MJ7%N`E95:%:D[]%"<4O533^2BSV/P[XJ\,>+XKF?PIKMAX@@LE::Y:Q\])[:
MU%W]ABO+S3KV"WOM.MIKDQK&U[:VY?SHP!F10?G\;E689?)K%8:<(1VJ)<U)
MZV5JD;QUZ1;4M5=*Z/<PF8X+&I?5<1&<EO"_+-6[PE:5EWMR[V;/EW]K$;5\
M`?7Q7^&!X:'2OM^"M,#B_*NO_3<3X_B[3%83RI2_]+/CKI^%?9GR*T\C]./$
M/Q/\&_#FPLM,\2ZC)'KEMHFEW']@6=I/<ZJZ3V5E-;!XPJP6336ES%<Q&]GM
M5EA821E@R[ORMY!F68XW&U:-)4J$L17Y:M5N$'^\?PI*4Y)WTE&#AHUS75C]
M+>=9?E^$PE*M5<JT:%&].FN:2_=KXM5"+T^&4E*S3M9G%?\`#4/PN\DE;'QX
M+G9#MB?0/#ZVXD+()E:X7QBTBQHID*N(&+[%!1-Q*=KX*QJIKEQE%U++W6JB
MC?JN?E;LM;/D3>ETKZ<BXNP7-9X:LH+9^XW;I[O.EZ^\[>9ZMX6\>^$/&@G_
M`.$6UVUU>6TMX[F\M4BO+2\M(G6U6226QU&VM[CR(;F\@MGN4C>W,S!(YGW*
M6\#'Y-F&6ZXF@U23LJL/?I]-Y+X=79*:BVT[)V/:P.:X'':8:LG4BKNG)<DT
MO\+^)*VKCS):7:N=4H`'7GZ=/ISVKR]OD>CM\CY-_:G\2BVL/#?@Z$R+/?R2
M>)=1W0S1J;"V:XTS1Q!<"81W4,U\NM&:)H3Y<FDVK*^695^_X,P*4,3F$TTY
M/V-.Z:]U<LZC71W?)%.VG+)7U:/B.+<9KAL#%Z1_?3]=84UY67.VO.+ML?%W
M3\/Z5]WM\CXO;Y'W]^SGX(MO#_@Q/$]Q$&UOQ8SS[Y(PLEAH=K-);Z=9Q^=9
M)+"]U+'<7\KPW,L%S!<Z7E%ELR3^;\7YBZN*IY?3?[O"6G47>K*-X]/L0EHT
M]YR3U1^@\*X!4,++'37[S$WC#RI1=O\`R::N_*,6MSZ%Q@@^G'M^5?&['U6W
MR%5NV".>.,``9!HV^0;#@2?;`QZ8Q1M\@V^0O/K[?0XQTI;?("2&&2:2*&&)
MYII'6*&*)&DEED=@L<<<:`L\C.0`H!))``S32;:C%-RDTDEO?9))=6]D#:BK
MOW5'KM9+SZ'Y6_$KQ2?&7CKQ)XA21);2[U!K?3'2TCL=^C:9%'IFC/+:Q$K'
M=/IEG:O.V6:2=Y9'9GD9C^W9?A(X'!8;"QLO84XQ;2M>=KSE;6W--REN]]V?
MC^/Q3QF,Q&)=[5)MQ3Z07NP73X8)+Y"^&?!QU[PKX_\`$OF3`>#M.T26WMK=
M8G>XO=7UN"W9KA'<.MA!HUKK<\DD:L5DBM@V$=B'7Q<,/B,%AG\>+G.,5=;4
MZ4JC=KWLFHQND]9+N*AA95L/C,0M(X2$)/UG4C!+[G*7_;K['"_IC\.E=9R[
M?(_2']GS7%UKX7:+%MNFGT*ZU+0+R>Y96CEFMKC^T;1;0A%*V\&C:II4&QB[
M!H6.0K*J_E?%N&^KYLZJ34<53A4V]WFBO9R2=NBA&36K7-=Z-'Z5PQB/:Y7"
MG=<V&G.GYV;YXMK_`+?:73W?)GM'3V_3I7S&WR/H=OD?G=^T?_R4Z\_[!&D?
M^D[5^M<+:9)A/)UO_3U0_,>)-,WQ'E&E_P"FH'@]?0GA'[0>*./$GB$<$'7-
M6'0''_$PN,@\U^&8M+ZUB4UI[6II_P!OL_9Z#<:-&SY6H0M;3[*.0NM(L+P$
M2P0,&R)(IK:WN+>=",/%=V=S')!=0.N5>*5&1U)5P5)!\N6"I*O1Q5"^%Q.'
MJ0JTZE-13C.$E*$N5IQ;C))ZKIKH>Q1S?%4\/6P=9_6\'7ISI5*55R:=.<7"
M<5*,E.*E%M:2TOH?G#\8?`<7P_\`&4^F60(TB_MH=6TA3)+*T-K</+#+9O)*
MN2T%W;W"(&>9_)-NTDC2.Q/[?D692S/+Z6(J*,:\&Z=9134?:0L[QYM4IQ<9
MVO+EYG#FDXMGXMG67QRW'U*%+F>'DE4HN33E[.5THR:LFX24H7M'F45+ECS<
MJ\LZ>V/PZ5[&WR/)V/NWP_K=UK.@Z%XG@:ZMGUC389;B3[3:%WU.SDETS6I!
M%IRQI8VTFM6&H2VUI)&CQVLMMG>"LLO\Z<49?_8N>XS#8=>PH5&J]",7&*5*
MK[W+&,$E&$*BG3C%I-1@MU:3_IGA+'QSSAW`XC$J->M1B\/7<TY/VM'W>:3G
M?FG4I^SJRDFTY5'L[Q7?Z?XWU"U58KR&.\1<`N28Y]J\<L,JQ^H'UKSZ.:5J
M:4:D542Z[2^_9G3B>'<+5;E0J2P\OY;)POZ:-+T9VMEXJTB]4K',8)PC,(+E
M?+R57=A9`2A.?0Y]J]2AC\/6:BI<DNTE;\=OQ/G<5DV.PB<G352G'[4'?[XZ
M27W6/(OB!\?1X;^''ASX<^!?M+>.KS2_MVK7^GRR`>%TU.6[UF0V=[!(L@UI
M8)X[@2(56S1O-=UECV1^APQP-]8SW&<79])8;+,)7E6P=.I)4_:_5[<N+KMV
M]GA:?)S4TW'V[BJDK89+ZQQY]QA6AEF"X.X<H3QV<9A3IX6M["$J\XSQ'N_4
M\-3@I2JXRLZBIR4(R=%R]G"^);]AX!X3@\&_"O1O#_Q(\0:9-X^\1W^MW5OX
M9\/?-IGA+3FTC2M)U#4-5UG4+J![S6-5L]1UNQLX]/BL(;3S+*ZG6^N8Q!O_
M`$"EG.'XQ6997DN88C`4,)&BL1C*5-0KU*>)C7488*51\U":E1DIUZM"4XQ3
M5"$:DX8BE\OGW!6;^%^*RNKQ;EF&KYIBXU*M'+I8B->EAY4)T]<>\.Y4:_-"
M<:E.AA\3*FU.#KU'RU,-+T"^^/?A3QM;7ECJUG=^$[O69V2ZGO)9]6T6S@<V
M[3W,E_I%@VI-YC&\VP0Z1*8@(5,TNYY$^-K>%N)P6*H5<IS"%?#4=>3$IPK0
M<8I12E3@Z=7FE=R;C1459)3>I[F&\4,+BL-5I9K@*F'Q%33GPUIT6G)N3<9S
MC4I<L>5))UN9W;<%H?7-[\0_`OCS1?#^D>`_$>G^(+N6ZAM[?1K*21===;"R
M\G!T&ZCBU'9E1M<VH5\$J3BORM\%<699B9UL?DF(BJRFU*BH8F-^:+?-+"SK
M1I_%[JFX\VO+?EE;]+I\8\+YCAXTL#G6'DZ3@G"JY8:5K22Y8XF-*4[<NK@I
M*.G-;FC?,\/J?*N6QUD1?IM3(Q_WU7T/#L>6A7EWFDOE'_@GSW$TO]HPT/Y:
M<G]\K;?]NF\1CZ=OPXKZ';Y'S&WR/D3Q/;7/P2^*EMXUL1,W@?QO<26OB-!:
M`P:==7MR;F]MUE"7!61)85U6V,:VTLB1WMC&/)BE>;]$P-2'$>1U,#5:^OX.
M,5&4KWYHIJC4YGS-\Z3IU7K*[F[+F@?"XN$\@SBGC::M@L7)\RC:RC)IU:?*
MK)<K:G26BLHQN^61]9QR1NB2QLKQNJO&Z$,CHPRKJP)#(RD$$'!!K\]E&5.4
MH3BXS@W&46K.+3LTT]4T]&GJC[F,HRBI1:E&2333333U336C36S70<>W4#/0
M\=.GX4MA[!\H]1C/H0,4;?(-AS'MTQ_CQ1M\@V^13O/^/.[]K:?KVQ$U=>7Z
M8_`]+8BC_P"G(G-C-,'B^G[FK_Z1(_(:OV\_'3H-%\4:YX=M-7M-%OIM.&MV
M]O:7UQ:N\%X;:VN!<"""ZB99+=)'`67809$S&QV.ZMA6PU"O*C*M353ZO/VE
M-2U49J+BI6V;BI-QO?EE:2M))K:CB*V'C6C1J.FJ\>2;CHW"ZDXWW2;2YK6N
MKQ?NMI\_T_#^E;[&(?Y_*C]`V\C?\*^([WPCXBT?Q'IZI)<Z/?078MY7GCM[
MR%&`N=/NFMI8I1:75L9;>4121N8YW"LK8(PQ.&HXNA5PU>"E2JQ<9)_@UV<6
ME*+WC))JS1MAL15PE>EB*,N6I1DI)^F\7;>,E>,ELTVMC],/%_CG0?"_@^]\
M917+:AI;64=SH&5@M9]:DU",'0XUMY;K,0G,L$TZQ/<26]NES,J3?9RK_DN`
MRBIB\UEEKDXQH5*BK325XPI2<9-)MZR=HQ^*TI)M-)GZCC,SIX3+5CTD_:P@
MZ4'UE4BI13:Z)7E+;W8NVI^97B+Q#K'BK6+W7M=OKC4-2OI%:6>XEDE\N*)%
MAM;.W$KN8+&UMHXK>"!2$AA@CCC`1%`_6Z%"EA:-.A1A[.E1C&,8]DDDKMZM
MZ:MW;>K=[GY;7KU<15J5JLN:I4DY2?FW?1+1);)+1+1))(S+6UN;V>*ULK:>
M[N9FV0VUK#)//*^"=L4,2L[M@'A03Q6K:BKMJ*75Z&23;22;?1):_<6-0TK5
M-)E$&J:;?Z9.02L.H6=Q92D+@$B.XC1L`D=N]*,HR7NR4DNS3_(<HR@[2BXO
MLTU^9/H$&K7.N:/:Z!+/!K=SJ=C;:1-;71L;B'49[B.&SDAO1)']D=;AXR)M
MZ!,;BRA<B:LJ=.E4G5:C2IQ<IN7PJ,4W)N^EDDVRZ,:DZE.%)/VDI1C!1NI<
MS:44K=;V/J7]J2T:PL/AE8O?7.J/96GB*T?4KU$CO-1:VA\+PM?7<<<DBQW,
MY0RR*KN`\C`,0,GY;A.=.K2S.K2IJC2J8N<H0224(2BG&*2T2BFDDM%;0^EX
MHA.E/+J52;J3IX=1E-ZN4HM*4FWJW)J^I\B?T_I7UNQ\MM\B2::6XEDGN)9)
MYYI&EEFFD:2:65R6>221R6=V8DEB223DTDE&UM$M$OP!M]=7W(Z8;>1J:)K.
MI^'-6T_7-&NGLM3TNYCN[.X14<)+&?N2PRJT=Q;R(6CE@E1XY8Y'CD1HW93%
M2G3JTYTJL%.G.+C*+5TXM6::+I5)T:D*M*3A4IM2C):--;,_2GX7>/[7XC>&
M$UGRX++4K6=]/U?3HKA)3;W<4<<J7$41;SUL+F&5'A>5,;EN(%DE:UD>OR'.
M\HGE&*5+F]IAZJ<J,W\5DTI1FEISP;2;2M)-22BVX1_4\GS2&9X;VG+[.O2:
MC5@MD^DHWUY96;2>L6G&\K<S^(OCSJ]OJ_Q2\2/9S3RV>G?V;H\*W$JRF"XT
MS2[.WU:&(I&@6#^W%U1T3!*B7#,S`LWZ3D%!8;)\!!?:I*H_6JW4\MN>R\DC
M\_SRM[?-<9+I"?LTO^O25-_C%OU9X_T_#^E>QM\CR=OD?KMI.E'0-*TG0#=_
M;/[`TK3="CNO-6=9X=%L8-,@>.525>(PVJ!"IV[0H7Y0*_$<PK>WQ^,K<W,J
ME>K*+O?W7-\MGK=*-E&VEDK:'[%@:7U?!X6C;E=&E3BU:VJ@D[K36]V_,N9Q
MGICWYZ>V:X]OD=/Z#1P?I]!V]NAHV#;Y$B\`=L=>W3CI1MY6#]!XX]L?ATI;
M!L<;\1M>3PQX"\7:V?MBO::'>06DMFRI/:ZIJBC2-%NR[1N%AAUB_L'DX!**
MRJRLRL/8R'#?6\VP5.SY83]K*RV5).IKH[)N*B_\22:;1YF<XCZKEF+J7M*4
M'3CWO4M35O./-S>BOLC\JNGMC\,8K]CV^1^3[?(^X/V>?"(U+X6>,(&*:5=>
M-YM;T!-7O(6N;1-+DT;^R+>]-M%`\LD5I?:AK)8QAY-T9\I1(@+?"<1YA]5S
MK*?LPP?+5DUJ^6I4Y:D>6SM^[I^;?-HE9-_:\/X'V^49DOMXOFI13VO3IWA*
M]^DZCT_N^9\1S0RVTLMO/&\,\$DD,T4BE7BEB<I)&ZGE75U((/0@BONDU96V
MZ'Q33B[-6<=&O0^L/V5?$-M;:GXH\+W$S)<:I;6.JZ4DMU#%`7TPW,&IP06\
MI#W%]-!>V<P$))$.EW#LI6/='\;QEA'4P>&Q<4W]4FXRM:RA5Y5S/KI.,(JW
M\^W5?6\)8J-+$U\+)\OUB"E#_%2YKI>;A*3?E#<^U6P!Z@<<8'(YK\W/OC\[
MOVCN/B=>>VD:1_Z3M7ZUPMIDF$\G6_\`3U0_,>)-,WQ'2T:7_IJ)X/7T)X1^
MS_BC'_"2^(-HZ:[JP/3C_3[CO7X;B],5B?*K4_\`2V?LU#^#1\H0_P#248>W
M';&/QP`:Y]OD:_H?+'[56F7%QX=\(ZTNP6NDZUJ.E2#RHQ(;C7[&&[A)F"[V
M18_#,^U&8JI=BH!9]WWO!-67^WT+^['V4XKL_?C)]]4H>6FG4^+XOI+EP-9*
MS3J0;\O<E%?*TOO/B.OO=OD?$;?(^T?V<)+75?!FM:-$JKJ>D^(Y;^XGE>9U
MET[6=-T^"PMA&SF*)8;O1M6D!CC5F-Z_F%@J!/R;Q'R=8K$Y=BZ34*\J52DV
MV[2A3FIQ5E=)Q=63NE=\UFVE&WZYX;<0?V=A<PP5:#J8;VT*R45&\)U(<DG=
MV<E*-&*:;LN6Z2O*_L5]X="9,MJ\1P2);?F/ZD+D#\0*_**N%QN$TJ4W**ZK
MWE]ZV^=C]BPV8Y;C5^YKQC/^67N2_P#`96O\KGG6OW&H:#=V%MIL=N+^[:QG
MM=4U>T#^&=&BNK^6SM=4\1O<6MQ%+IWGV&IE+1+:]DO3I-W;QV\FR0+]-P]E
MF$E3CGN>5HX+)<+5C&*FN:>,K1=U0HT^64JD$U^^DHM<JE%6Y:M2CX.=XS-,
M1B)<-<+8&MFW$6*H3FX8>,FL#A^5\V)K3BTJ<U'6C%R3YN6<K\U&G7WO$'PR
M\)?##X,:CX@L;^3Q!XP\6PVJ:UXFOY([BXG&I,MY/IUK'!<3QV<'GIOD?SII
M9ID+2SNJ1)#X_$?'F9\38VME].FL!DF&G*5.C&ZJ5E#EC3GB97M*S3J0HPC&
MG3<HJ7MITH53[7P:\.L#P_Q3DF(Q4:F+SOFYJU2:M'#RC&<YQH0<>:FMJ=2K
M4;J3496]E"I.D?*?Q&U>V'A3X<>%;=XY9=+L=<\1ZBP:<SVM[XGO;6WATZX2
M6".-=FF:!8WL;0/,K1ZT@=_,1HXOU;PPRM83)\1F4HQ57-*MHRC*3O0PKG3A
M&47:,91K2Q+]U7<91YI.RC'\N^DMGG]I^)..RV$W*EDD8TFG&*2K5:=.<^5J
M\G'V4<.O>:2E&7+%:N7M'P_^#'A35_#_`("L]=T4?V]XJO[-[W4UUC4&F33M
M3-Q?VT=C#87@LK:9=#2V;9/;SR1W#3"<\"&'RN)O$/,<JS7-<)EU+"UL-EE*
MW--2J.5>,8\Z;A4I\L:=6?L9TU>2E3E[R;Y8_-\->'N79EE&68O,9XFEBLPJ
M<W+!QIJ%%RER64Z=2[G2A[6,W:+4X^ZTN:7I?C7]E3X7^&[JP6VO_&KPS22R
M74!UC1EF-O!)"#';3/X;D$#LC,!))%.%.#L8`@_)Y;XO\1XB;>(P&7.E3E"\
M:=+$PDXW?,E*6*J*,FE9/DDD]7&5K'TN.\)>'J$(^PQV81J24N5SJX>48M+W
M6XK"P<DF]4IQ;6BE'<W_``S\/6\/V,,?A7QU\0K"PA,T=KHOB'6=%\4Z';I+
M/!-.;;3)O#EI'83326T0DGLS;3,JE3)M=@?L8<6X?.L-&KC<BHN[:35:2FK6
MU52-.,U=K5;-))W/D:W"U7),2Z&#SJO[J3:E2BZ>JV]FYRCIWT?:QWYNWT73
M-3U+Q3K&BPVEEF\?48[:30M/L+)!L,-Q_:.L7WVBZEN'@A@V31O+++';Q0RS
M3Q@\,:$,?65'+,#6C6DV^1UHU8J*NW;]S2<8QT]Z<Y::-MNYNZLL%2E5QV+I
M.E!)<RI2IN^EK_O:G,W_`"PBKO965CG;F/PG\5_!=]%:75MK'A_6H[VP2\MS
M*CV&I6N/*E:'=#-::G97#6EXEO<*F]'MGDCDM;M?/Z*2S'AW'T*U:A*E4BKN
M#DN6K3>DH\\'*+_\FY)*,G&Z1SS^HYY@JM*E656G+122?-3FM8RY9*,DU\N:
M-U>S9S'PGUS4/[.OO`7B:[AD\5_#V2W\/RHUWNEU+P[;0)#X<U73H+B"WGDT
MB/2X[6T1A$QACALFN/)>^AC/?Q)A82JTLXPDO:8+,%%\RM[M9)J46K+E;4+M
M.[4XU$[<J1QY!B)PIU,KQ2Y,7@&X\O\`-2NG&2?5+F232MR.F];GK1/`&,$<
M>F,?E[5\QL?0[?(4#MQT[4;>5@V\K"M@=,\?F/PH_"P;?(J7P"VMT`<C[+/[
M8_=-[5UY?IC\#TMB*/\`Z<B<V,TP>*_Z\U?_`$B1^0U?MY^.GH'PW^'VH?$;
MQ`-%L[R#3K>WA6^U._FC:=K73UNK:VGDM;-'3[;>`7&8X&FMT<IM>>('>/.S
M/,\/E.&^LUU*2E)0A&"UE-IM*[:44E%MMO1+2[LGWY;EU;,L1]7HN,>6+G*4
MMHP32;LM6[M));MZM*[7WCX/^#GP^\(10^5X=TO7K](@EQ?^*=/L?$/VI_,D
MDWG3=6MY]/MMHD\L""TC)2-/,:1P7;\XQ7%&;8BHW2K?5*7V:=*,=%=VO.2<
MI2M9-IQBVKJ,;M'W^%X=RS#0BIT?K-1;SJ-N[MK:"?+%7V5F^CD['@G[2'PX
MT+1;'3?&WA_3]-T87>L_V)K6G:?]CTZSFN+NQN+W2KG2O#]G:Q164<<6D:HE
MW);[8=T]@!#'([O<?4<*YOB,;]9PN+J^UK45&I"3Y5+D?NRC:*5U&7*[N[O.
MS>D3YWB7*Z&"5#$X6DJ-.;=.<5?EY[<T6DV[<R4DTK+W597;9\D]/P_I7V&W
ME8^3V^1];_'34+F/X/\`P-M(TLH]/UC0])FD2*$)<)>^$O!'A6R24L(0JI<1
M^*+AWVR%I)8V>5<A&;YG*,+"&<9]B%&,7[2G"+2LUS1]K5Z:*4G!O75IMZI,
M^DS;$2>49)0N[.G*<ET]RU.'_@*<EMHMCY(Z?A_2OIMOD?-GZ%_LZ>$O#VF>
M`-)\3V36]UK_`(D34VU>Y(C:YTM+'7=1TRWT17`W00O:Z99:BT?!<ZA&S[E2
M'9^:<8XFO+'T\(Y..'I4XSC#:+G)R3F^[2]Q7ORI2M9RG?\`0^%<-0A@I8J,
M4Z]6<H2E]J,8VM!=E=<[MK)M7ORQM[EJ.EZ9JUJ;+5M-L-4LS)'*UGJ=E;7]
MHTD3;HW>VNXI(W96&1N4X-?+8?$XC"5%5PU:="I'3FA)IVNGRNVDHMI7B[Q=
MM4SZ.MAZ&)INEB*4:U/?EG%-7LU=7V:3=I*S71H\WT#X-^!?#'BJ#Q=H5A=V
M-_!;:C"EB;Z2;2[>6^CMX5O+&WD7S[:Y6V?5;>1)+FXMWCU!!%!;M;;YO:Q'
M$F88K+JF!KM2E.2YJR]R;IWNX.,4HZNR<DE>"<91DY.1Y.'R#`X7'0QE!2BJ
M:?+2;YH*;5E-.5Y:*^C;M)IQ:44CP_\`:RZ>`/8^*_T'AJOI^"M,#B_*NO\`
MTW$^=XNTQ6$\J4O_`$L^.NGX5]GM\CY%'WU\'_@GX2TW0-'\1>(=+L/$FNZE
M;V&KPC5(3>:5IUO=6KRQV2Z1<EK'4@T5S$9GO;>Y_>0+Y/EJ&\W\XSOB;&K%
MU\)@9?5:6'G*G*5HNI.4&XR=WS*,.9>ZDN:RNY+F<%]_D_#V#6&HXG%Q6(JU
MX1J*+;4(1FDXKE5N:5G[W->*>B7NJ3V?BK\%_"GB;0-9U+P_X;L-'\66]H+O
M2O\`A&K*UT:SO);$22-I4F@Z9##I[B]A,D:R0V\$ZW`M7,QBCE@N8R3B7'1Q
ME'#XVJ\3AZ\HT[M14J<I-1C)223<;M<ZDW:.L=5:6F;\/X.6$JUL)15"O0BY
MI0ORS4$VX<MVDVE[K27O63=MOSL_I^F*_2OP/SS;Y'TM^S!XEGT_QCJ?A7-]
M+9^*]*DGBL[3:8?[9\,Q76J6NHWR>4[/;VN@/XH3Y#'M:]5V;8C!OF.+,*J^
M52JV;GA)PJ*VONM^SG??1*7,]K<M]D[_`$?"^)=#,E1;M#$PE"W3F@N>+]?=
ME%?XK;G@/B+6)/$/B#7=>ECC@EUO6=3U>2&*-(HH9-2OI[UXXHHP$BC5IRJH
MH"J``.!7T=*G&A2ITJ:484HQA%+1)02BDDMDDK'@5:DJM6I5D[RJSE-OSDVW
M^+,J*-Y98X8QEY9$B0$X!=V"*"3T&2*MZ+T,TMD?K_CCICKZ#IQUQP:_!MOD
M?M:_(0'C&2.^/0#WHV^0;``1R#C&1@\`$=<#Z4!MY#P.!CL?;\/I1MY!M\B0
M'''3MZ#BE^@?A8^8_P!J;6VLO"'A[0D,BR:]K=Q=.T5S!M-EX?M8C/;7=J"9
MMLMYK&F312,%C+:?*%+LA\O[C@K"WK8O&M-*G!48;6;FU.>F]XJ$.RM-[]/C
M^+L3R4,+A%O.;J27907+'Y2<F_6/3K\)]/P_I7Z'M\CX1?D?J;\+=*ET'X;>
M!]'DF,QM]`M[PAK7[+-;2Z]/<>);NQG1X(Y'FM+W6;FV9Y0S?Z.%5C&J8_'^
M(L2L3G&+DI7A2DJ4=+6]DE&26BO[ZF[ZWOH[6/U7(L/]6RO"0:Y92C[27_<1
MN:]+1<5\NY^?GQBTB;0_B?XTLYI+>5Y]:FUI6M?*\E(O$<47B""$+`=D;PP:
MG'$\:A=CQ,A52I4?I^4U_K.68&MS<TI48*4M/C@N2>VB?/&2:6ST/SG-*'U;
M,<92Y>51JS<5VC-\\-_[LEKUW*'PQ\0_\(KX^\*ZVTMM;P6VJQ6U[<7<?FP6
M^F:HDFE:I<.NUB&BTZ]NI%=5+(Z*Z_,HJ\RPOUW`8O"I*4JM*:@I;<Z5Z;>C
MMRS47=*ZM=:HC+L1]3QV$Q%W&-*I'F:WY&^6?;[#DMS]3]PQZ;0,=#R.^1C^
M5?B6Q^O[?(_.[]I#_DI][C@?V3I'MC_1V]*_6N%M,DPGDZW_`*>J'YCQ)IF^
M(\HTO_343P:OH3PC]G?$^1XE\0GIC7=7..G`O[C&?RK\-Q?^]8GRJU/_`$MG
M[-0THT?*$?\`TE&-G`'/`'W1CC\ZY_PL:K\CYT_:@GFC^&^F6B.!;3>-M'N9
M4\M"3-:Z%XJB@?S"N]`J7EP-JL%;>"P)1=OV'!<Y+,<33O:,L-*37G"K24?/
M13DOGY*WRW%L5_9^'E;6.(BD_)TZM_\`TE?<?`U?I1^>GV7^R;Y'V'XB[HP;
MG[7X)$,I>0%(/)\9?:(@@;8P=_LQ)92P\D!2`S!OB>-81>&P-6WO0JSBGY3B
MF]-M7"/I;3=GV'"$FJV-I])0IR?K&4DO_2F?6XXP/8<=A]?I7YV?=K2W2Q@Z
MKX7TW5VN9)3=6DM[HA\/WC6$[VT5YI8O;O4HH;ZQ`-I?7-OJ%Y)<V]W<02W-
MM+%;26\T;6EN8=XXS&4L-'"X;$O"PA&K"$J=.BJM*-=J554JSINM2]I*,7+V
M<XOFC&6CBFML+/#X?,*68XG`T,TG"IAZLZ&,=:KA:TL+?V'UG"JK"AB8TTY1
M5.O"I"4)2ISC*$I1?@'B#X)>);*PO+'PMX@>]T>=DE?1-08QN6A;?$8Y%#1-
M(K%@&VQ'D\G)KXK$9#7IWE0FJL5LGI)+\GTVMZ']2\/>.G#F+QF%Q?$^0?4<
MUH1<5C\':<'S+E?/3;C-1:?655+I8^6O%$5_KOQ"DT74=4TIKJVU'1O`PUE+
MHQ:(+7PS;Z?X,L+\7UVD7EZ8MAI5M)]HF2+$2^8Z)RJ_TAE=%91D.!I8J<*:
MR_!4O;3YK4XNE13JRYI*-H)J3YI*-HJ[2/X8XHQDN+N.\_QN48;$5WQ'GF,J
M8'#^SYL546-QU1X2C[&BZO-B)*I3I^SI2J7J/E@YW3?Z&?#B236O'_A:^CAA
ML=+AFO=1LK>SBDBT^WMVT?4(K>WA6=B\,*+<(B"1F8!47))R?Y6SS$_6,-F6
M*E9U\=4=2I:Z]ZI7567*FY-13O9-MVW;W/Z>PV53RC$8?*YQ<?[+7U>S<9->
MPI.DDY1M%O17:25]DMCO_BYJL%KJ4"W4\<$=M9@[G*KEIY-Q"$\N2(Q@"O$R
M:C.5*?)%R<I=.R77MN:YC-*=.+=E&-_O?_`,G0Y4N-)L+B-65)[=)D5UVMMD
MRRY7U*D&OU7+Z3H8.A3>\8Z^KU_4_*,TJ>UQ^)DME-I?]NZ?H>"_M0%A\/;#
MYB!_PE>F@CIP-,UD@<#ID#\J^ZX,_P"1I6\L+/\`].T3XCBS3+:/3_:(?^FZ
MIF?LKV#P^#_$6JEF,=YXD.GHA)*(^EZ787,CJO0,RZO&">XC7/05V<;/]YET
M=N6-9_>Z:_1G+P?&U''2Z.=-6](R?_MWX'I7CG0+C2]:TWXG:%'*^I>'+.6T
M\2:;`S!O$'@YF,VHPI";RVCFU+3HC/?VD;./.GM8HV69D@C'E9-C(8C#U<AQ
M3Y:.,;]A4;?[FOHX)IM>Y*<8VC&WOMIIJI)Q]+-,+/#UZ6<X5?O<(DJU-+^+
M0VG;3XXP;U=_=2>\(I^EV]Q!>V]O>6D\5S:W4,-S:W,,B217%O/&LL$T,J96
M2)XF5U<$A@P(X-?/5*<Z-2I1JQY*E&4H3C_+*#<9+2ZT:MI<]VG.%2G"K3?-
M3J1C*+Z.+2<7\TTR497C^'V[`CUJ"MOD2;?QP,8Z9],?09I;?(-O*Q4O1BSN
M\#C[--T/(Q$PYSVKLR_3'X'RQ%'_`-.1.;&?[GB_*C5_](D?D)7[>?CI]._L
ML\>,?$'_`&+3\?\`<4TZOD.,],LPW3_:8_\`IJL?4\(Z9A7_`.P>7_IRD?<W
M(!Z\'('3&0!_*OS38_0MCYN_:B!7P!H_&,>,;#VQG1?$'%?7<&?\C2O_`-@L
M_P#T[0/E^+=,MH?]A,/_`$U6/@VOTP_/#ZW^,6@O>?!;X3>((EF9M"T3P[9S
MI&FZ*.SUKPYIN^ZG?_EF%O-,L(5/0M>8ZXS\IEE>,.(\\PSTE65*I%Z6_=14
M6M[W_>W5D](O:RO]/F5!RR#)JZVH<\&O^OFJ?HG2MZM'R1T_#^E?5GS&WR/3
M/A]\6/%?PX^TP:,]G=Z9=R_:+G2-3ADFLS=%8HFO(6@FAFM[LP0I$6678RJO
MF1N8X]GDYEDN!S11^LP<:L%RQJTWRU(QOS<NJ<91O>RE&7+>3CRN39Z>79OC
M,LNL/).E)\TJ<U>#E:W-HU*+M;6,E>RYN9)(^FM#_:F\+WD@37_#NKZ&S/;Q
MI+97-OKEH%,6VYN;ES%83VZ+.-R10VUVVQL%F9,R?)XO@NM%WP6+C-7TA63@
MTK?SP4E)WV7)!6>^FOU&&XNHNRQ>%E3:^U2:FK_X9<KBDNTIORUT^@O#7BOP
MYXQL+G4O"^K6^LV5E-#;W<]LES&]G-<F[^QI>6EY!#<V)N5L+UX%N88FE2TE
M>,,L;$?*X[+,;ELU#%T'33TC-6E3E:Z]V:NKZ7Y7::5FXJY])@LPP>.@YX6L
MJG+;FCM./^*#LUVO\+:=F['RW^UC]WX?^Q\5_H/#72ON>"O]QQ?_`%_7_IN)
M\=Q=IBL)Y4I?^EGQW7V9\B?K#X(Q_P`(;X1&<?\`%,:#U.,8TJTZ`5^)YIIF
M>8^6*K_^G9GZ_EVF7X'RP]'_`--Q.LBD>%XY89'BEA=9(I8W9)(Y48,CQNN"
MCJP!!!!!&1R*X8MP:E%N,HM--.S36J::U33V['8TFK-73T:>UNS7F?CS=0&U
MN;BV)R;>>:'.,9\J1HR<=ONU^\K9=#\5:Y7;^73[CN_A/J=QH_Q)\%W5J=LD
MNO66EMV_T?6V.BW8S[VM_,/QKS\WBI95F*>RPU9_^`TY27XI'=E,G3S+`-?]
M!%*/RE-1?X-GG[H\+O%(K1R1.T;HX*LCH2K(RGD,K`@CL17HI]OD<#5M-K=`
M1FC=70[71E9".2&4@J0/8@4@6ENEC]@L8S@8X..<XQTQ]:_!MO*Q^U[`$/UZ
M$CKCG@?RH_0-AP7'/_UNG7CIUHV^0?A8D"\#M[]!QTI;?(-@!P#[<?3'>C;R
ML&WR/SA_:`\4#Q'\2-4M[>?S=.\.10:!9YB>!A<6B^9K/FQM-('E36IK^`3)
ML$D-K;DH"*_7N&\''!93AK?'B8JO-]W42<=+NW+34(Z63:;M=L_+N(,5+%9G
M7_DPS]C!=E3;4NU[SYWZ-*]DC@_A]X>_X2KQKX8T!K:6[M[_`%>U&H002"&4
MZ3:M]LUATE*MY31Z5;WDF[:<>7D`XP?3QV(^IX/%8FUW0I3FE>UW&+<5>SM=
MI*]F>=@J'UK%X;#[*K4A!OM%R2D^FT;OY'ZM/*[LSR,[R2,SR.[%G:1CN9W9
MB2S,Q)).22<U^(.3DW*3<I2=VV[MMZMMO5M]6S]ABE%**2BHV22T22T22Z6_
M`^%OVI/#DUAXG\/^)DM4@L?$.E7&G_:$W;KS5_#TT37S2@DC?'IFLZ#&-N!M
M"Y&02WZ;P?B'4RN5%V7U6M.,4OY))5%?7?GE/LK6Z[_GG%5#V680K)66(I1;
M?]Z#<';M[JAWUN?+U?6;?(^8/UD\'>)O^$P\+>'_`!/)>&_NM8TJSO-6NVA\
M@R:ZT2IKZ"/S'^6+6DOX0^[YQ$'VKNVK^,9SAOJ>:8ZBMHU7*.EK1J)5(KK\
M,9I?*^FQ^MY5B/K678.M?65.*D_[T/<D_P#P*+/A/]H_'_"SKS'`&D:1[=+=
MJ_1N%O\`D283UK?^GJA\#Q+_`,C?$=/=I?\`IJ)X/7T)X1^T7B=?^*D\08.T
MG7-64$>IOYP>/;^E?AF+TQ6)\JM3_P!+9^S4-*-'RA'_`-)1@[<'@'KS]1QW
MK#;RL:[>1\X?M0G;\/\`2QC[WBW3E_W<:1KS@CW^0CGUKZW@S_D:5_+"S_\`
M3M`^7XMTRVC_`-A,/_358^"J_33\\/LS]DN%6L_B+-YD:O%=>"HUB+J)766+
MQ@SR1Q9W/&A@0,P&%,L8)!<9^*XUE%83!0NE*5:32ZVC!INW9.4;]KKN?8<(
M1?M\9*VD:<%?I=R;7_I+^X^O`A'^'/&!@9K\YV^1]WL.`Q[;?J",#L*-OD&W
ME8JWFH6>E6=YJ5^7%AIMM/?7K18\T6=E$]Q<F(E6'F"&-]N0><<&NC"45B,5
MAL/K%5ZM.FVM&N>:CI>]FKZ:/T,<15^KX>O6_P"?%.<__`(N7Z>1^;/P3T2R
M\2_$[0;36();O3U_M;4KR-$$@>6RTJ^N;$7"LRJ;1]66PCER>4E8`,Q"M^L\
M05(4<DS#GCS0J471<>ZK6HVLVM+3U\K[GYKPW*O3SW+,1AJLJ&(PE>&)IU8-
MQG3J89^WIU(R6L91G"+BUM*Q^A+>'X(5C73B+1(%1(8E#*D2H`JK&RG*!0``
M/:OY_P`5D5.;;PTU23^Q)-Q^_5KTLS^@L+Q?B7*4LRC+%U)R<IUDU[24F[MR
M3LI-O=W3/F_XR>.[CP7KFGPZCIMIXLU2[M5EBLO$<^LMI&FZ/!/"EO<6[Z)K
MFGW5QJ-W=6^HP-')(D-O!"S;;B:\C?3/M.">#,#B<)B<1F$+J-5THTZ3Y%S)
M1FZDI1LY.THJ,=$O><DVUR_'<:\=8K"XG#8?*7R<U.-2=2K%2=KR@J482O&*
M3BW*6K?NJ+BDW+Z&\#:ZGB/PAX=UN.R;35O],MW^P'A;9HP8'2$[F+6I>)FA
M9B&:)HV8*Q*KCF>!AEN.Q&"ISYZ=!Q46U9\KC&44[:7BI*+:LFTVDKV7%@,9
M/,,'0QE2/+4KIRDNG,I.,FO*33:\FM7N>0_M._-\/+'_`&?%6FGO_P!`[6%_
M]FKW^#5_PJ5O^P6?_IVB>)Q9_P`BVEY8B'_INJ2?LOSLOPTOK8I&$C\;:U=K
M(`XE8W.B>%K=HW.\J8T^P*5`12#-)DL"H6^,ZDGF&%I:*-/#J2[WG4FG\K0C
M;3OOTCA*"C@*\^LJ[B_2-.FU_P"E,^C$F:)ED1FCDC97C=&9'1T(*,C*05=2
M`01C!KY"+<'&4&XRBTTT[--:IIK9KHUL?5-)IJUT]&GM;M;L<KH%C<Z`W_".
M>6LFB06LEUX:NX[B\NI[;38KOR;G0=56:/;8OI3W>GQ6+!_)GTZZLH86EN=,
MU$Q>SF%L=AZ>:PDG77)2QD$M5547&%?1**A6C!)I*,85%RKF<M/*P2>"K3RZ
M4;4%S5,+*^GL[ISHN]WS492]V[;E3:>G([]+@<?4`=L8[UXNWR/5V^0N3GCC
MH0.F.W3M2V^0;?(JWH'V*[_A(M9__13_`*5V9?IC\#Y8BC_Z<B<V,_W/%>5&
MK_Z1(_(*OV\_'3Z=_98'_%8^(/;PR_3MC5=.KY#C/3+,-_V$P_\`358^IX1T
MS"O_`-@\O_3E(^[%4C'U`';MUSGM7YG^A^A;>5CYM_:EP/A]HV.WC'3_`&QC
M1?$-?7<%_P#(TK^6%G_Z=H'R_%NF6T/+$P_]-5CX(K]-/SP_4#PYH>F^)OA-
MX5T#5X1/IVI^!?#5O<Q8`=1_8FGO%/"S*PCN89TCFB?!*20HXY45^3YMBJV!
MXCQ.*P[4:M"I%QNKK6E&,HM::2BW%V:=F[-.S7Z=EN&I8S(<-AJR;I5:5G9V
M:M)N+3Z.,DFKIJZ5TUH?('C3]G7QMX>FDF\.0/XOTMI=MNFF1.^O1JQMHXHY
M]%4&2[F:XN'C3^SVNV9;9I9([<,$'VV6\2Y=CE&G.?U3$.RY*K2BY:*T*GPR
MU=HI\LW;2!\?C^'<?@G*=*'UJA':5-/F2UMST_B6BNW'FBOYEL>`.CPN\4J/
M')$[1R1NI1T="5='1@"KJP(((!!&#7T*?_`/!M;RL-_I^E/]`V\CH/#/BG7_
M``?J::MX=U.YTR\""&;R)&6"\M1-#<-97]OGR[VR::W@D,,JLN^&-P`\:,N&
M)PU#%T9X?$4HU:4U9QDON:>\9+>,DTT]4[FV'Q-?!U8UL/4=*I#9K\FMI1?6
M+33ZH]^^/_B:T\8^%?A)XFL8YX8=5L_%$LD%Q&(VM[^W;P[9ZK:QD2/Y]M!J
MMM>PPSG89HH8Y6BA:0Q1^)P_@'EKS+"7<H4\0G"35N:$J4)1?1-J_+)K3FC)
M*UK+VL]QBQ\,MQ22BYT9*45]F<9N,EULKJ\;Z\K3ZGS#7T1\^?JYX)./!OA/
MD@?\(SH([GD:7:<?I7XGFG_(SS'RQ5?_`-.S/U_+M,OP'_8/1_\`343J1G@=
M@1].O%<&QV;?(_(O6&5]6U1TQL?4;UEQTVM<RE<>V#7[S!6C%=DOR/Q:?QR]
M7^9T'PZ4GX@>!@`3CQAX:.`,X5=9LF8X'8*"?PKAS73*\QZ6PN(_]-3.O+/^
M1EE_EB:'_IV)L?&#2CHWQ/\`&]IY=K`D^O7>KP6]EG[+:VNO[-=M+2$-)(R)
M!:ZC##M9V93$58[@:>5XCZWEV#Q%U*52E#F:VYTN6:W=K3C)-7NFFGJ/,Z'U
M7,,91LXJ%67*GTA)\T/_`"5KY'FO3\/Z5W['"C]@+#5K?Q!9V>O6<:PVFMVE
MOK%K%&BQ1Q6VI1)>0(D2@+$BQ3*H0`!0,`<5^'XZFJ.-QE))15&O5@DM$E"I
M**22T25M$?L>$J>UPF%JWO[2E3E=[^]"+OZZEP';T[9[8SC@=*Y/P.C;R`$\
M=5[\YH_0-OD(<CC.,=NGTHV^0;?(S]2OHM*TW4]5G2X:TTC3-0U:]%M"T\XL
M=*LIM0O98X5/S^7:6TTAR0`$))`!(Z,)AY8O$X?"PTE7J0@FE?EYI).5E;2*
MO)ZK1/5&.(K1PN'K8B2]VA"<VKVOR1;M?SM9:;O9GY):GJ-[K&I:AJ^I3O=:
MCJE]=ZE?W4AS)<7M]/)<W4\A_OR3RNY]V-?N,8J$8QBN6,4DEV2T1^-RDY2<
MI.\I-MONV[MD%O<7%G-'<6L\UK<0G=%/;RO!-$V"NZ.6-E9#@D9!'!--I-6:
MNNPDW%W3Y6MFM#8_X2GQ./\`F8]>&/\`J+Z@,?\`DQ4^SI_\^X_^`K_(OVM7
M_GY+_P`"?^9GWNJ:GJ1C.HZC?7Y@#"$WMW<71A#[=XC,\C>6&V+G;C.T9Z"J
M48Q^&*CZ)+\B92E*W-)RMM=M_F4>GX?TIBV^1]\_LU>)FU7P')X?N+V2>Y\*
M:K=6UI9M'MCL-#U9WU:S\N8N?,,VMS^)'9-B[,`Y;S/E_-^,\-[+&X7$K:O2
M<&K?:I2U=_.-2*M;3EZWT_0.$L1SX.OANN'J*2_PU5HO_`H3?S/GW]HW_DIM
MY[:1I'X8@:OI^%M,DPGDZW_IZH?.<2_\C?$>4:7_`*:@>$5]">$?M'XF&/$O
MB#VUS5L>V;^XK\,Q?^]8GRJU/_2V?L]#^#1\H0_])1B=.V/Y?YS7/M\C3;Y'
MS!^U/J=I!X.\.Z,Z9O[_`,2KJEO)^\&RST?2]0M+Q,!MGS3:Y8'Y@6_=_*0"
MV?M^":47B,=6M[U.G3@GY5)2DU;;7V2]+:;L^0XOJN.'P='I.I.=O^O<5%:^
M7M'_`$CX6K]$V^1\&?<O[*NE0V_A;Q-KJS;KC4M?CTB2WQ(#%#HFGV]W!/N*
MA,2R:]<)\K%A]F.X`%2WYYQM6BZ^`H+XJ5.I4:\JDHQCKMO2EINK>:/N^$*3
MC0QE;I4G""]:<7)Z>E1?TCZF!QQTP![8ST%?#[>5C[!:?(3&!WXX^N!1MY!L
M<?\`$"XM[/P'XXEN5#1_\(;XIACRSH%NKC0K^VL7!C93N2]EMV`)()4!@RDJ
M?7R"E&KG&7QDKJ-53MMK33J+;LXIVV=K.Z/,SF;IY7CI)V?LI1^4_<?X2L?*
M7[*FDRR:YXOU]98%AL-&L-#E@<1M<2-K=_\`VC'-;JP+*D7_``C3K)(F"/M,
M:$XE(;[3C*O[/+Z%!2Y77K)N.EW"G%MZ/6T9NFVUL[)O77Y'A*AS8VO6Y;JA
M2LGKI*<E;_R6,U;U['VOE<8'&WH>0./4^M?FNWR/T']#X4_:H\@>.?#@A9RY
M\$V;W2LRLJ7)\1^)T`C`0%$-K':G#%CN+'.&"K^I<(TU3RA25VZU:I-KS7+3
MT\K06]];^A^<<53<LT4=O94:<5]\YZ_^!?<?9OA2T^P^$O"6GO:R6$^G>$_#
M&FW5M(<N+_3]#T^SOY'`1-C2WL$\I0@E/,V%G*EV_/\`.:WM\UQ]2UE[:<5K
M?2F_9IWTW4;^5^I]QE=+V.78&GLXT:;:VUE%2:^3=CQG]IB//PYB;&/+\1Z6
MW?C_`$;44[_[U>UP;IFE7I_LU3_TY1/'XK7_``F4_+$0_P#2*IM_L^Z8EC\*
M?#URORMK,^MZG)P>7AUS4-''3_IGI*?E4\82OFT5MR8>FE_X%4E^IIPK%1RN
M_P#-6J/[E&/_`+:>S#MZC\,$=!S7RNWR/H]O*P&*"1HI)8S(]J9);8K]E5XK
MDVT]NC)+=V%XL"O'/+#*\<(F\B>=8989'66/IPE>-"I)58N5"M!TJL4H\W)*
MSO'F5N>G.,:D-ESPC=VN85Z3JPCR-1JT9*I3;O935U9V^S*+E3GUY)2MK9DV
M/3M_(>W:N7;Y&^WR'`8].P'3C%&WR#;RL5KY?]#N_06MP<]#Q"_%=F7Z8_`^
M6(H_^G(G-C-,'B_*C5_](D?C_7[>?CI]0?LK?\CEX@_[%EA]/^)KIM?(<::9
M9A_+$Q_]-5CZGA'3,*_EAY?^G*1]V$<YS@9QZ`8'IZU^9[?(_0OPL?-7[4W'
MP^T;_L<;#\<:+X@_05]=P7_R-*_EA9_^G:!\OQ;IEM#_`+"8?^FJQ\$5^FGY
MX?JI\/CCP!X%[8\'>%O;&-"L*_'^(M,ZQ_\`CC_Z;@?JV1Z93@?*G_[=(Z[&
M!['CZ$]/Y=J\7;Y'J[?(IZCI>FZK!!:ZQIFFZQ:03K<Q6>KZ?9ZK8K.I3]Z;
M&_@E@9CY:`[D.X(`V0,5TX?&XO"?[KB:M!)\UH3E&-U;>*?++9)IIIK1Z&%;
M"X;$JV(P].M967/",FEY-IM;Z6M;='R-\>_A!X;T+0?^$S\+6?\`9$EI>VMM
MK&E6JLVF3VU_/=*-5B\Z[)TZYBO)=/M!:6L(MY(IU=5@>W<WOWO#.>XK'5:F
M"QDE4J1IN=.IRJ,G9I2C/EM%_%'E:BGI+F;;3/B>(<EPV"HPQ>$BZ4>=0G3N
MW'5-QE&]VM4U)-M:JR5G?Y"Z?A_2OM#Y';RL;]UJ5W/X:T32Y79K33=7\0SV
M88Y$1U"V\/?:(H\_=3?:))MZ;IF/5CF%%*I*2T<E%/Y.5OSM\BW)^RIPZ1E)
MKYJ-_P`C`Z?Y]*O;Y$?A8_5OP4,>#?"7;_BFM"QWP1I=IVK\3S/3,\Q\L37_
M`/3LS]?R[3+\#Y8>C_Z;B='<:AIVDVUQJFL&:/2-,AEO]4:W*K<)I]E&UQ>M
M`SHZK,+:*4H2C`,!D$<'#"T?K&)PV'U7MZM.GIO[\U'31KKU1M7JK#X>M6>U
M"G.?_@$7+]#\@<D\DDG.23R23U)/UK]R6GR/QH]E^`&EC4_BIX=\RUDN;734
MU35+G8P06WV;2[M+"ZD8HV(TU>;3AC'S%U7*EMP\;B&M]6R;'2M=R@J25[?Q
M91IOO\*DW;K:VFYZ^0T?;9M@X[*$G4?_`'#BYK[Y)+RN=_\`M2>&%T_Q+HOB
MFWCA2+7["2QO1$D_FG4M&,2K=74C`Q+YVG7=E!$J,"1I,I9!C<_E<'8M5<OJ
M81OW\'-V5FOW=5N<=7HWS^TVV7+==7Z7%>$]CC:6*BO=Q,+-_P!^E:+VV7(X
M6OU3UZ+Y;Z>V/PQBOK]OD?+;>1^CW[/_`(T'BSX?V5C<333:OX.2W\/7YE=Y
M&_LU(G7PS,I%LD4%J-)M3IT4/FS2;M`GD;8DD:U^8<6Y?+#8]8R*_<XQ7;Z1
MJ02C);67-%1DKN[?/TB?HW#&.6(P/U63_>X-\OFZ<FW!_P#;NL7V2CW/;0O'
MTP`,8Q@]*^3V^1]*'0]A@Y/8`]Q1L'Z$;9VCM^F`.OK_`$H6GR#;Y'BOQ_UZ
M30?ACK(B%Y'-KMU8>&[>ZM6"1P/?-+>WD=VQ0[K>YT72]6MC&K(S&<')5'!^
MGX2PWM\UC5:?+A*<ZE^G,[4XINS_`)Y22T?NWV3/GN)L1[#*Y4T[2Q$X4]]>
M57G)I=O<Y7TM+S1^<5?JA^:GL/@?X)>+?'NB?V_I=UHEA8M=W%I"-6N-0@FN
M#;+%YD\*VFF7*-;^:[Q!BX.^WE!4!06\+,^(<%E6(CAL12K3J2@JB=.,'%)N
M44FY5(._NMVM:S6O1>UE^18S,:#Q%"I2A",W"U24T[I1;:4:<E;WK7O>Z>AV
M(_9<\?=M8\'_`(7^M?\`R@KSO]<\K_Z!\5_X!2_^7G=_JEF2_P"7V&_\#J__
M`"D?'^RUX\=T0ZYX-B5G56D>^UTI$&8`NXB\.N^Q1R=B.V!PI/!<>,LK;2='
M$Q3:5W"E9>;M6;LMW9-]DWH)\)9DD[5L.[+1*=2_HKTDK^K2\SYJ(*D@C!4X
M(/!!'!!'8U];^A\QM\CZ`_9LUR73?B*FDA0\'B32-1L'62Z:WAMY]/A.N07H
MC,J1SW0CTNYM(UD#'&IRB,>8XS\[Q1A5B,HKR4>:>%<:T>EE%\LWNM%3E)VU
MO;172/>X:Q'U?-*4+\L,1&5*7W<T/GSQBD^EWTN5OVC?^2F7G;_B4Z3[?\L&
MI\+:9)A.EG6_]/3%Q)IF^(Z6C2_]-Q/"*^A/"/VD\3#_`(J3Q#V_XGFK>V/]
M/N.E?AF+TQ6)Z6JU/_2V?L]#2C1\H0_])1B@8]OPQ@"N?]#3]#\^/VB_'=OX
ML\76NC:5>&[T/PE;36D3Q3>;93ZY?O%+K=Y9@VT31J$MM,T]^9D=]%::*1HI
MDQ^M<-9=/+\MA[6+C7Q+]K.+NG!-)0@TTFFHI.2>JE*2Z'YCQ#CX8W'M4I<U
M'#+V<&MI-.\Y)JZ:;T36C44UN?/E?0[?(\+;Y'ZE?"KPO)X1\`>&M%N(FAOT
ML?MVI1S6J6EU%J.IR/J-W:W:*26GM)+G[%O<[BEG'D*`$3\>X@QGUS-L5--^
MSH2]C!::1I>Z[-;J4^>:;UM+ILOU7(\+]3RS"T[)3G'VL]_BJ>\DT]G&/+!_
MX>O7T/@8]`!TSSCH/2O%_0];;Y#,'Z9/`!`QCOGZ"C;RL'Z'DOQOE>+X6>+V
M3C=9V4?'!VRZK81/S[HS`U[W#*_X6\#Y.K^%"H>-Q!ID^,]*?_IZF<-^S/H)
MTWP%=:S-8RV]SXAUNZE@O)-X2^TC38XK"T,*,H79#JL>O1F520S%D.#%SZO&
M>(Y\;A<,MJ%)SO?K5E9JUM+*G%[ZWV5M?-X2H>SP>(K[.M545_AIQT:?^*<E
M\ON^C%`QZ`=,@#K7QNQ]7M\CY.^+'@%?%/QK\`6<C746E>(=(!U*XF8PQD^'
M+K5;_6=/TJ=(KG9.VBC31&SP[4NM3!D419D;]$R/,J>#X;KUVKRP$JD>7^:=
M22E3VN[2E4C%MK2SZ*Y\+G.7SQ6?X:BG:.+A!M]HTTU4M?2ZA"Z7=H^M9)99
M9))YW>6:1VDEED=I)99'8O))([DL\C.2Q9B2223S7YXVVVVW)RU;;NV^K;ZO
MS/NDE%))**CHDNB6WI8\"_:13?\`#.X;&/*UG29/0C,DL7(_[:5]5P;IFM3_
M`+!JG_I=(^:XJ7_"9#^[7I_^DU$=#\#)9C\)?!,$C92TM-9B@&Q$V13^*-=O
MBK,B@R9FO)F#.6;#A<[54#DXHG*6=XN+=U35&,5V7L82M_X%*3UUU.GAR*AD
M^$LK.7M6_7VLU^22^1ZMC'3CH>>/U[5\_M\CW-A1QWZ]>V"/3GVHV\K!^A(I
MX_W>.G3TZTMOD&WR)`,9_P!GMUZ4?H'Z%:^^6RNQT_T6XZ#TA?BNS+],?@?^
MPBC_`.G(G-C-,'B_^O-7_P!(D?C]7[>?CI]/_LK''C+Q#_V++_A_Q-=-KY#C
M33+,-Y8F/_IJL?4\(Z9A7Z6P\O\`TY2/NT$9]`#UX`&!_P#6K\SV^1^A;?(^
M:OVI<?\`"O\`1R.WC'3P>^<Z+XA(P?I_2OKN"],TK^6%G_Z>H'R_%O\`R+:'
MEB8?^FJQ\$=/;'X8Q7Z:?GA]<?$SXAWGASX:?"_PKH=Y?Z;K6H^$/!VN75_9
MS/:O!I%MI44%K#%,L0?S+C5+4MO@FC:-=+>.162ZQ7RV#RJ%;.<VQ^)I1J4N
M;V-.,XIIWI0565I1LUROV::;3O5BT?38S,IT,IRO!8>I*G4Y(UIR@W%Q49R]
MG&Z=T^9<[O:W+!K<J^$OVH=5MFCM_&VCP:I$J@-J^AQ0Z?J1;=<R237&EETL
M+EV9[>)4M?[,CB2$G9(QYY\QX0PM?FJ8"I]4JZODE>5%O5V_GIW=M8\\8Q5E
M3-L!Q5B*/+3QM-8BFK+GC:-5)65VM(3LEM[C;WF>Z6'QZ^%=[%`Q\3?8YGA,
M\EK?:7J]O):[-Q:":9;%K9I]J@A8;B8-N4*S-D#YBKPKG-*7+##PKQM\5.K!
M1[6M4=.6EK_#9)[[V^BI<2934BG*O*@U]F=.=]/."G'RTE?3T/"?CM\9/#_B
M?1[?PGX-O)]1LIY[2_UC5A:W=C:31PPI<0:5!!J5M!=2O'?.&GD>"%%DTZ,0
M/<1REU^IX;R"OEU2>,Q;4:\H<D*46I<D6XRDYR6G/>*246XI7UE=<OS>?YW0
MQM.&$PEY48R4YU&G'F:348Q3LU'6[<DFVE9))W^4^GM^G2OK_P!#Y7]#USQO
MX87PU\.OA4\L/E:AKX\5^(;UO,27?%J`\-_V3L9,[$_LB*R<Q$DI)-,#AB0/
M/PF*CB<3F$86<,)4C033O=QIQE/;9QG.4&M=8ZZZ+T,7AGAL+E[DG&6(A.LT
MU:R<N6'JG"$9)Z?%\SR/_/Y5Z&WE8\_;Y'T1\/\`]HC7?!^EV^A:SH\/BC2[
M""XBTZ3^T)=*U>U!@ABT^UDOVM;V"XTNT>(LL)LEG99GB^U+&D*P?-9EPO@,
M=4G7A*6$KSNY.%G"4W]J5-VUNKODE#F;;E>3;/H<OXCQF!IPH3C'$T::2BI-
MQG&*VC&:O[JV7-&5E9*T4D+\0/VA]9\8:&^@:1HP\+VE]"]OK,R:J^HWE_`T
MC;K2WF2PLA964L!$4\12=IEWJ9%BE>)IRKAC"Y;7ABI5IXG$4N;E;BH0BW=<
MR@G)\RBW%7FUJY6347%YEQ'B,=1EAH48X:C.W,E)SFTM>7FM%*+:3=H)Z)7L
MVG\[=/P_I7T^WD?.GV_^RWX.N]-TK6/&UU%/;CQ##_8ND,?/B6ZT:QOUFU.8
M`.(KNTFUO3[6(;D8QSZ!)@@YKX#C+'N^'RVFVDE[:J_OC3CH^EIRDFK:TVG=
M,^XX2P/+&MCYJSE^YI^BM*I+5=7RQBT_LS36J/>/B'X*M_B#X3O?"MQ=1V+3
MSV][IU[.T_V33M8LUGBL=0NH[:">1K=(KN[@E,5O-*+>]N1"OF.M?,Y+F4\K
MQU*M=^PE[E:*ZTWUM9ZP=IQM9MKENE*5_H<UR^.88.I0LE5C[]*3^S-;:]I*
M\'O9/FLVD?EYK>BZIX;U:_T+6K.2PU32[A[6\M9&C?RY4P0T<T+O%<6\D;))
M%/"\D4T<B2Q.\<BLW[#2JTZU.%6E-3ISBI1E%W3B]FC\IJ4JE&I.E5BZ=2FW
M&47HTUNC3\)>,O$O@75#K'A?4YM,O)+:2QNU0)+:W]A+)%-+8:A:3*T5Y:F>
MWMY@DB-Y<UK!/$4GMXI(\\3A</C*,L/B:2JTI;Q?X---.,ETDFFNAIA<57P5
M6-;#5'2J1V:VMV:=TUW331]>>%?VJ/#,T2IXVT+7=-G2.)7N/"]OI^MQ7,H1
M?/E6SU;5]*:RC:3<4B-U=%5P#*Q!)^)K\$^^_JN.M3^S&K"\EZS@TI:WVA&V
MUG:[^PH<7Q4$L3@VIK>5*7NOTA/6/ISR]1OBC]JCPW`KQ>"O#VMZD6AE6*Z\
M3QV&ABWN"C"&233])U+5OMD*/M+1B]MF8`@2*3N!0X)M.+Q6/O!;QI4[2>G2
M<VU'7_IW+M9;HK\7Q46L+@VI=)59*R]80UEZ*<?4\E\!_'3Q%#\15UOQ?J:S
MZ/X@^RZ/J\;1RPZ;HMBDB)8ZA8:?8C;"+`[FD(AN)9HKB^=Q->7'G5[>8\/8
M2OEKPF$HPH5:'OT96UY[14E.7Q2]I&*A*4G+:$FGR11X^`SW%4<P6)Q5:=6E
M6M"K&_NJ%WRN$?AC[-MR225TYJZYVSJ_VJ?$T5QK&@>#88_*N-`2^U/6")Y0
MYO-4%I!8Z?>V;2;(+FQMK"XG0F-9-FO,&9EVA>+@[!2P^#Q&(J4W"I7J\BOH
M^2C>.WV;5'4BTTG>.NB1V<5XN-7%8?#4Y*4</#FE;;FJ6:5^ON*$DU=6EZGR
M;T_#^E?8;'RGZ'ZO>#?#</@[PKX?\+1,[?V+ID-O<,]VM]&VJ3L][K<MG.L4
M:BPFUNZU&>"-5/EQ3HA>4J9)/QC.<9]=S+%XA.\.?DIV=U[.G[D6GM:27.[:
M7DWK>Y^MY5A5@L!AL/:THP4IW5GSS]Z5_1OE5];)+H=.<`$`>GMC'_UZ\S;R
ML>AMY6&@XZ\8QT&0>U&WD&Q^8OQ@T9="^)GC&Q26&5)=6;5D-O#]GAA77H(-
M=6TCA"(J"U_M'[-A%"9MSL^3!K]HR?$_6\LP-?FYI2I14G:UYT_W=1VLOMQE
MLK=M+'Y)FV'^J9CC**7+&-1RBETA/WX+KM&27?OJ<?X<UA_#OB#0]>BA6X?1
M=6T[5!;/))$ER+"[BN6M9)(F#I%*L1C8J0=LAQ7;7HPQ%"M0FKPK0E3DO[LX
MN+VLUH]UJCDH598>M1K0TG0G&<?6$E)?BCV']I%8X_BCJ"17$%W$FF:6L=U;
M,[VURBQ.$N+=I$1F@D4!T+(A*L"5!X'C\-TY4,IHT9Z3HU*\)6VO"O4B[;:7
M1ZW$,XU,TJU(:QG"C*/HZ4&OP9X+T_#^E>[^%CQ-OD?3EY^U?\1KV\N[Z?1_
M!8GO+B>ZFV:;K:IYMQ*TTFQ?^$A.U=[M@9/%?*5.#\LJ5)U'7Q,7.4I-*=*R
M;;;2O1;MKI=M^;/IH<5YC3C&"HX>T4DFX5+V2LKVK)?@CD_%?[07Q!\5:6^C
ML^DZ#97-O):ZB/#]I=6]QJ,+SK-MGN]1OKV:U^5!"18O:"2$O%,)%ED#]N!X
M;RO`3C5A1=>K3UC.M+G::=TU%*--2B[<LE!25DTT[WX\9Q!F6,A*E*I&A2DK
M2A23@FK6:<FY3LUO'FL[V::/#^GX?TKWMO*QXOX'T1\`OA6WC'5#XIUFV)\+
MZ!?Q1Q1SVTCVVN:W;K%=G3@TMNUM<VMG#):37L+.6VW]E&8FCNW:/YOB/.'E
MF&C2P[2Q>)O&#?\`R[@E:52VW,FTH)V3;<O>4'%_0</Y2L?B'5K)_5<,TY+^
M>>\:=^UE>=KNUHZ<R:_0$'``SC'3I7Y1M\C]+_"POW<\],#H!T]J-O(/PL(K
M#=]W;@$`<-C!RN#^?6C;Y!L<)\4=+&K_``Y\;6N=OE>&-8U7UR=#LY=:(P/^
MP?UKV^')<F=8#I[TU]]*<?U/)SV'/E.-7:"E_P"`3C+]"7X=Z?8Z9X`\$VNG
M1R1P?\(GH%W,DBJK'4;_`$NUOM7=55W_`';:K<WKH202C*2J$E%SSVM[?-\P
MFKKEJNGK_P!.DJ7G_)IY&F34O897@8?].HS^=3]X_P`9'8L<#H01]Y1SGW_"
MO)6AZ6WR*$VG6%S=Z??W-I#+>:4UQ+IUTR+Y]FUW;-:77E2K\PCFMW*NF2K;
M48C=&A76%>M2IUJ-.HXTL0HQJ0^S-0DIPNN\9*ZDK-7DD[2DGG.C2G4I59P4
MJE!R=.76/-%PE9]I1=FMG9.UXIJ^>A[#MZC_`.O66WR--OD>0_'?37U#X5^*
M!&LSSV*:=J,,<,?F[EL]5L7O&FP=T<,6G&\F9P&QY`W`*69/I.$ZT:.<4X-?
MQZ=2G%]$[*HK^3]FUI=W:]5X'$M&53*JKC_RXG3FUY7Y']W/=^29U/PXL8K#
MX?>!K>)=B/X1\.WI!X'F:EI-IJ,[#W:>[D;IWKEXB=\ZQ_E.*^ZG!+\$=.1Q
MY,IP*6GN7^^4G^IV9P<8ST'7`Z9':O%V^1ZVPBC'L!QV..,^V*-@V^0]>/88
MXQQWZD?E1M\@V^1,6"?7MCMQ2#;Y%6\#/9W2J"2UM/L506))B<`#'4DG&*[,
MOTQ^"Z6Q%'_TY$YL9_N>*_Z\U?\`TB1^1G]FZB/^7"]&/^G6<=/^V=?MW-%=
M4K>9^/<LE]EZ>1]-?LMVEU;^,/$#3VUQ`A\-,H:6&2)2W]J:<0H9U`SA2<>Q
MKY#C-K^S,/9[8F/_`*:K'U/"47''U]&O]GET_P"GE(^X&P>"!CWZ<="*_-%I
M\C]!V^1\X_M/0S3^`='BMX99BOB^P;9%&\A"C1M?!;:@)"Y*C/N/6OKN#&EF
ME?6W^RS_`/3M`^7XL3_LVA97MB8?^FJQ\)?V;J(_Y<+WC_IUG[?]LZ_3.:*^
MTE;S/SU1DOLO3R9].:I^SSKNN^$_#7B70=:NM4UR]\->%I9/#^MFVM&6.72+
M?$%CJUQ<00VEO:P/9PPVUU&BB**1VN@56-_F9<287"YE7R_%4O80IS2C7B[P
MO*/,_:1LG!7=N9.2N[R48IM?1KA[$U\!0QV&J>VG*FFZ,E:22]VT)7L[):1:
MCHM')M(^<M=\->(O"]S'9>)-"U?0;J:%+B"#5].N].DN+:15>*ZMA=Q)]IM9
M(W1TFBW1NKJRL0P)^CI5:5:"G2J1JPDDU*$E)6:TU5T?/U:-6A+V=6E.E./V
M9Q<7IILTF8G3VQ^&*TV^1GM\A41G98XU9G9@J(H+,S,=JJJC)+$X``[T;>5@
ML]%]Q]2_";]G^[U1H]?\>VEYIFG13*UAX>G0VM_J)@E999-6BD'G:=8;XC&L
M#)'/.K-(##"(GN_D<]XDI8*$L+@*D*V+E=.::E"C:Z>UU*HG>T'=1:O-.RC+
MZG)>'JF*E'$8V$J.&C9Q@TXSJ]5O9QI]VK.2?NM?$K'[4G]H3^)/"FGQ6LL]
MM;^')=3AD@_TC#:CJMY8RQRI#N-M*IT1&V2;7*2QOMV.C.^#XSCEU>K5;O7Q
M$Y*4G=R2C"+DVVVVYJ2=];J_6X<5-/'4*5./NT*$5:*TBW*;4;)65HJ+271H
M^?\`PCX0U'Q-XGT'0#9ZI!#JFJ6=I=W-MITMS-8Z>\RG4=06!C&LBVE@MQ<L
M'DC7;;L6=%!8?2XK$T\+AJ^)D[QH4YU&DU=\D6^57:U=K+S9\]A<-/$XBAAX
MIQ=:<87L].9I.3\HK5^2-'Q_\.?$7P^U6XM-3L[R726NYX-(\0?8I8--U>&,
M+(ABE#2PPWRV\D+SV8GDD@,H!+(R228Y?F&&S'#PQ&'FFI+WH77/3EUA*.Z:
M[[-6<6TTS7'8#$9?7E1K0:47[L[/DG'I*+VU6ZO>+T>J.`Z?Y]*[OT.(^A?A
M)\#=6\6WT6K>*K'4-'\*VPMKE8KF">RO/$(E2*Y@AL1)Y<L>ERV\B2/?QC#(
MX2V8NS2VOSN=<08?+*4J5"<*^.?NQIIIJD[+WJJ7PI734':4[Z:7DO?R?(Z^
M.J1J5X3H8.-FYM-.HND:=][]9JZCYNR/T#58K>*&&*.&""V@AMK:VMHXX+:U
MM;6)+>VM;:VA18[:VAMXXXHX8E1(XXT1%55`'Y55JU:]2=:M-U*LWS2D]V_^
M!LDM$M%9(_2:=.%&G"E2BJ=.FE&,5HDEHDOZ_$-^<#!`QZ\#'0$UGM\B]OD>
M1?$_X0:%\1[47._^R?$UK"([#6(HPZ/&CAOL>JP#:;RT*F4(RNDL+N'5F020
M3_19)Q#7RG]Q4BZ^#D[\E[2IMOWI4V[K75NF[1E+6\&Y2?A9OD=',E[6$E0Q
M4593M[LTMHU$M=-E-:Q72222^"O&/P[\6^!;RYMM=TJX6S@NFMH-;M8;B?0]
M0^:402V>HM"BXGBB,J03+!<JA`FAB<,B_IF"S'!X^G[3"5XU;+6-[3AJU[\'
M:4=4[-JSM>+:U/SW&9?B\!-PQ-"5.SLI6O"7^&:]V6C5U>ZVDD]#B?\`/Y5V
M[?(X]OD']*-OD![O\._@%XN\87B2Z[:WOA'P\EM]L>_U2REAO]05EM9+6UTC
M3;CRY93=17<<R7LRQVBP13R+)-,D5K=>%FF?X'+82C[2-?%1^&C"5W?2W/))
MJFM4_>]YKX8R/:RW(L9CI1;IRP^&ZU9QLK?W(NSFW;=>ZNLEHGYMXMMY+SQ-
MKDNEIK]_HL.HW%EH%QK!N;[4CX=TY_[/\/0W=T8$$KP:);6$`V1Q(JPJD<<<
M:JB^Q2?+3@I<L963DHZ+F>LK+I>5WUWU;9Y557J3Y%*4$[0<KM\BTA=V6T4E
MHDNR2-SX7>$-1\2?$'PGI1TB:[MSJT6H:A;75K<"VFTG1$DUK6([C:%/DG2M
M/O-V&7C/(ZCFS'$_5<!BZ\)+GH4:DHWVYU%\E[-:<UMFGV.C+L,\1CL)0E%\
MDZL%+2WN73ET_E3/TY`(/4Y!)/3^'^8&?2OQ/8_7EH+Z=B/3'&.F<=J-@V\A
M.!P.`#U']!BC]`V^1\5?M0^&KE=>\,>(K:-9DU32KS298+6%6N$GT*YBN3=7
M8A!?;-!KMO%')*HR+!T5B(BJ?I7!V)Y\OK8>4TWAJSY5=>["HE):;V<U4:;Z
MW733\^XLP_)C:%>,+*O22;5]9TVTW\H."TVMYGR]_9NH_P#/A>_^`L__`,;K
MZ_FBNJT\SY;EDOLO3R9T?B6^U+Q%-H]P^DWEO)IGAW1=!<+;W+K-_8EH+"*Y
M!=2V^:"**1P<`2.X4;0*PH4J>'C.$&E&52I4M?[52;J2W;^W*3[+961O7J5*
MTJ<I1=X4Z=/;I2@J<>G\L5\SG/[-U'_GPO?_``%G_P#C=;\T>Z^\PY9?RO[F
M21Z1JTIVQ:7J,C?W8[*Y<_DL1I<T5]I*WF@4)](O[F;MM\/_`!Y>Q-/9^"?%
MUU!&%,D]OX;UF:&,,ZQJ9)8[,H@+NB@L0,L!U(K*IBL-1BY5<12I0CNYU(Q2
MZ*[DTEKHO,VIX7%5&HTL-5F^BC3FWIKLD^A[K\//V;=6U1TU'QZ\VAZ<K.(]
M%LY[=M:O%-JLD,\UPJW%OIEI]HFC#1L);E_LMQ$T5J6BG;YG->*\+A$Z6`<<
M9B/YDW[&GI=/F5O:/5>["26]YIKE?T.6<,XG$-5,=S82BMHZ>UGTV=_9KSDF
M^T;/F/MRQL=.TJQLM)T?3[72=(TRV6UTW2[%72TL+97>00PF:2265VFEEFEG
MN)9IYYIYKBYEFN)Y99/SK%XNOC:\\1B:CG5F]^B72,5]F,>B7XN[/O,-AJ.#
MHPH8>FJ=.&R7XMO=M]6]2SD`@9QC],5S;?(WV\K`'&,>G3G'Z^U&WE8/T$/'
M0]\9S_A1MY!L9NLZ5#KFCZMHD\KP0:MIE_I<TR(LKPPW]K+:2R)$S*KNJ2LP
M4L`2,$BNG!UEA<7A<1)-QP]6G4:6]J<XR:5[:Z::HPQ-%U\-B*"?*ZU*I33>
MRYXN-^NURQI5A/I^B:'!<VQL9#HFE2_8VDB:2U1K*)8XIHXG<PR*J_<?:Q0H
MX&R1&;;,XM8_%RYHRC4JU*D)1E&2<)SE*$KQ;MS1:DD[.S3MJC/`/_8\-&SB
MZ=*G"491<7&4(*,HV:7PM-/I=-%K:?RY^F`,YSZUP[?(Z]O(;MP`.!\I/7&,
MX([?A1M\@V\AOW?IQQ].31^@;?(BN;6SOK>>PU&V-UIUY#+:ZA:B0PFYLKE#
M#=6PE"L8C)`[IO"DKNS@XK;#UGAL10Q$5=T*D*B5[:PDI)7UMMV9E6I1K4:M
M&6D:L)0?I*+B_P`&4-!L)-*\,^#M-FPMSI_@;P/9WL89&-M?V_A+18K^TDVD
MA)[>[2>&1,[DDB=6PRD#T,\G&IF^.E!J474T:=UI%1>W9II]FCCRF$J66X*$
MERRC2C=/[_U-/'Y8^O`&/PKR=OD>CM\ARKC`],<$\G@]:/T#;Y#P,=/?(^G3
MBEM\@V&'Y3QZC^5/]`V)/N]!CCZ8Q]*6WR#;Y#6)&>3QQ],4+\@7W!G:/U_*
MC\+!^@I_EG\.*>WR#;RL.487ZC^M+;Y!M\AV./Q_+'I1M\@6@UAM7(X.<?F?
M\*>WR#;Y%>X@@O(+FQNH(;FSND:WN;2XB2:VN(,AS#/!*K)-'OCC;:ZD90'&
M0*THUJV'EST*LZ$[6YH2E"5KK2\6G;1?<C.I2I5H\E6G&K#^6<5*/W--=3EV
M\`^`BL"?\()X*"P`A,>$O#Z,=SLY\UUTX-.07('FE\#"CY54#TZ>?9Q2BH1S
M"JU'^9J;W_FFI2?S>FRT2.&>397.5W@:2?\`=CR+3RC9?@:NG>'O#VD3SW&C
M>']!T.:ZBB@N'T31-+T;SH8MA2.5=-M(%=`T:.00<N-YRY)/+B,QQ^+36)QE
M:M"5KPE.7)I:WN)J"V3TBM5??4Z*&!P>%:>'PM*C*-TI1A%3_P#`K<SWMJ]M
M-C5(PHZ@X/MC!&*XEI\CJ_"PX*,$]""!Z<&C\`_"P\*!^!QCZ&C8/T'*,(W4
M!TDB<=`T<J-%+&P[H\3NC*>&5B#P350J3I34Z4Y4YQVE%N,EI;1IIK30F4(3
MBX3BI1>\9)-/7JG=,RM/\/:!HUXFJZ1HFD:7J<<@ECU'3M-LK&^CD!W"1+NU
M@25'R`=P<'CK74\RS&2Y98_$RCV=>JU]SE8YXX#`PDI0P=",ELU1II_>HFF2
M0!VZ#TQGBN+]#J7Y$7\6,D8+#TZ<4]OD&WR'@8"_[HZ]L>U+;Y!^@I/0=L=/
M3M0M/*P?@*DDD#QS0N\4T#"2*6-V22*2-@T<D;H04=6`(8$$$`CFJBW!IQ;C
M*+333LTULTUJFK:`TFFFKIZ->6QS%_X*\':E<R7FI>$_#5_=R-^\NK[0M+NK
MB0GG,D\]HSN>3U8UVQS3,HKECF&)BELE7JI?<IG&\OR^3O+`X>3[NC3;^]Q+
MVC:%H?A]Y3H.BZ3H;.DD4C:1IUIIC21RQM'+'(;*&,NCH2K*<A@2#P:SJ9AC
MZL7"KC<14A)6<9UJDDULTTY-->1=/!8.A)2I82C2E'9PI0B[K;511L@DX]N,
M<UR;'3^@\?R<#Z`8Q1M\@V^0UN`/9G3'.,`^GKQ0M/D'X`!SWX?:.3P`N?YT
M?@"T^0Q5'Y8_4T]OD/;Y!Z>WU[9`_E2V\K"V^0F<<>X'T'^2:/P#;Y#P``.,
M8P![`8Z4?H&WR'8``[=?:C;Y!L."C!/]WIZ<>U&WE8-OD-Z'\/Y"A:?(-OD0
M/Q)MR0!QCTP,TUT\@VT[`.!Z=!Z>W\J-OD&WR)!P<>AP/8#&*6P;?(8>#CIA
MB/RI_H&WR&@X/X?E1^@;?(7.,?4?AQ1M\@V'9P%]SWI;?(-OD.!(7TP#^&!1
M^@;>5@!.Y1DX(R?7(([T;?(-OD/([=BVW'H,9Q^=&WR#;Y#"`"?;G\\"C;Y!
MM\A.GX'\L<4]OD&WR))7>1WED=Y)9&>221W9Y'D9BS2.[$EG9B223DDYH;<F
MY2;E)MMMZMMO5M[MOJQ)**22Y5%626EDM$DEM83&"!R!CZ=C_A0M!K0%Z'M@
9X],8Z4MOD&WR'?=Q],^F/RQ1M\@V^1__V0``
`

#End
