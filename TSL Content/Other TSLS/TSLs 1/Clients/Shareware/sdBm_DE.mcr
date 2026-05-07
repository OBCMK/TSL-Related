#Version 7
#BeginDescription
Dimension beam extends in beam axis direction.





#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	Beam bm= _Beam0; // would be valid if added to a beam in the drawing
	if (!bm.bIsValid() && _Entity.length()>0)
		bm= (Beam)_Entity[0]; // when the shopdraw engine calls this Tsl, the _Entity array contains the Beam
		
	if (!bm.bIsValid()) {
		reportMessage("\n"+scriptName() +": " + T("|No beam found. Instance erased.|"));
		eraseInstance();
		return;
	}

// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String strParentKey = String("Dim "+scriptName());
	reportMessage("\n"+scriptName() +": " + T("|DimRequests with key|") + ": "+strParentKey);

	Vector3d vxBm= bm.vecX();
	if (_ZW.dotProduct(vxBm)<0)	vxBm *= -1;							vxBm.vis(_Pt0,20);
	
	
	Vector3d vyBm = bm.vecY();
	Vector3d vzBm = bm.vecZ();
	Point3d ptBmCenSolid = bm.ptCenSolid();
	double dLenSolid = bm.solidLength();
	
	int nDebugColorCounter = 1;

// possible view directions in length
	Vector3d vArView[] = {vyBm,-vyBm };//
	String sStereotype="Kerve";
	
// Add the length dimensions.
// For a perpendicular cut, there can be in total 8 possible dimlines in which
// this cut contributes one point. Given a certain view direction, it is either the top point or the bottom point
// of the cut that contributes to a parallel top or bottom dimline. The two points are also valid when
// looking from the -vecView. 
if(1){
	
	for (int v=0; v<vArView.length(); v++) {
	
		Vector3d vecView = vArView[v];
		Vector3d vecLineDir = vxBm;
	
		for ( int p=0; p<2; p++) { // 0 for top point, 1 for bottom point
		for ( int lr=0; lr<2; lr++) { // 0 for left beam point, 1 for right point
	
			Vector3d vecPerp= vecView.crossProduct(vecLineDir);
			if (p==1) vecPerp= -vecPerp;
			vecPerp.normalize();
		
			// calculate the dimension point
			Point3d ptLR = ptBmCenSolid + 0.5*dLenSolid*vxBm;
			if (lr==1) ptLR = ptBmCenSolid - 0.5*dLenSolid*vxBm;

			Point3d ptDim = ptLR + 0.5*bm.dD(vecPerp)*vecPerp;
	
			// compose a DimRequest
			DimRequestPoint dr(strParentKey, ptDim, vecLineDir, vecPerp);
			dr.setStereotype("*"); // add to any chain dimension in the same direction
			dr.addAllowedView(vecView, false); 
			//vecView.vis(ptDim,lr);
			dr.vis(nDebugColorCounter++); // visualize for debugging 
			addDimRequest(dr); // append to shop draw engine collector

		}}
	}
	
	

	
}


	
// adding the refpoint
	// check for VALLEY________________________________________________________________________________________________________________
	AnalysedTool tools[] = bm.analysedTools(2); // 2 means verbose reportNotice 
	for (int t=0; t<tools.length(); t++) 
	{
		AnalysedTool tool = tools[t];
		AnalysedDoubleCut ct = (AnalysedDoubleCut )tool; // explicit cast
		AnalysedTool tool2 = ct; // allowed without explicit casting, because a AnalysedCut is derived from AnalysedTool 
		// ct = tool; // not allowed without explicit casting
		if (ct.bIsValid()) 
		{
			reportMessage("\nTool "+t+" is a cut: "+ct.toolType()+" of subType: "+ct.toolSubType());
			Point3d ptOrg = ct.ptOrg();
			ptOrg.vis();
		}
		else 
		{
			reportMessage("\nTool "+t+" is not cut: "+tool.toolType());
		}
	}
	// find a potential valley line
	AnalysedDoubleCut cuts[] = AnalysedDoubleCut ().filterToolsOfToolType(tools,_kADCValley);
	
	Point3d ptValley[0];
	if (cuts.length() >0)// valley found
	{
		ptValley = cuts[0].bodyPointsAlongLine();
		ptValley = Line(bm.ptCen(),vxBm).orderPoints(ptValley);
	}
	
	// loop view directions
	for (int v=0; v<vArView.length(); v++) 
	{
		Vector3d vzView = vArView[v];
		Vector3d vxView = vxBm;
		Vector3d vyView = vzBm;		vyView.normalize();
		vxView.vis(ptBmCenSolid  + vxBm * 2 * v * U(100), v);
		vyView.vis(ptBmCenSolid  + vxBm * 2 * v * U(100), 3);
		vzView.vis(ptBmCenSolid  + vxBm * 2 * v * U(100), 150);	
		
		// compose DimRequests
		if(ptValley.length() >0)
		{
			// dimrequests in beamlength
			String sTxt[0],sTxtName;
			sTxt.append(T("|Anreiﬂpunkt Traufe|"));	
			sTxt.append(T("|Anreiﬂpunkt First|"));
			DimRequestPoint dr(strParentKey,ptValley[0] , vxView, vyView);//
			dr.setStereotype("*"); // add to any chain dimension in the same direction
			dr.addAllowedView(vzView , false); 
			//dr.vis(211); // visualize for debugging 
			dr.setIsChainDimReferencePoint(true);			
			addDimRequest(dr); // append to shop draw engine collector
			
			dr =DimRequestPoint  (strParentKey, ptValley[0]+vxBm *U(0.0001), vxView, vyView);//
			dr.setStereotype(sStereotype); // add to any chain dimension in the same direction
			dr.addAllowedView(vzView , false); 
			dr.setNodeTextCumm("<>" + ": " + sTxt[0]);
			addDimRequest(dr); // append to shop draw engine collector
			
			if(ptValley.length() >1)
			dr =DimRequestPoint  (strParentKey, ptValley[1], vxView, vyView);//
			dr.setStereotype(sStereotype); // add to any chain dimension in the same direction
			dr.addAllowedView(vzView , false); 
			dr.setNodeTextCumm("<>" + ": " + sTxt[1]);
			addDimRequest(dr); // append to shop draw engine collector	
			
					
		}	
	}
	// END check for VALLEY_____________________________________________________________________________________________________________



// Add the width and height dimensions.
{
	Vector3d vxDir[] = { vyBm, -vzBm};//vyBm, vzBm,
	Vector3d vxView,vyView,vzView;
	for (int v=0; v<vxDir.length(); v++) {
		vyView = vxDir[v];
		vxView = vxBm.crossProduct(vxDir[v]);
		vxView.normalize();
		vzView = vxView.crossProduct(vyView);
		double d12 = bm.dD(vxView);
		
		Point3d pt[0];
		pt.append(ptBmCenSolid + vxView * 0.5*bm.dD(vxView ) + vyView *0.5*bm.dD(vyView ));
		pt.append(ptBmCenSolid - vxView * 0.5*bm.dD(vxView ) + vyView *0.5*bm.dD(vyView ));
		if(ptValley.length() >0)
			pt.append(ptValley[0]);

		for (int p=0; p<pt.length(); p++) {
			// compose a DimRequest
			DimRequestPoint dr2(strParentKey, pt[p], vxView , vyView );
			dr2.addAllowedView(vzView , TRUE); 
			dr2.setStereotype("Section");
			dr2.vis(2); // visualize for debugging 
			addDimRequest(dr2); // append to shop draw engine collector
		}

		
	}
}


	if(ptValley.length() >0)
	{
		Vector3d vxView,vyView,vzView;
		AnalysedDoubleCut adc = cuts[0];
		vyView = adc.vecN1();
		for (int i = 0; i < 2; i++)
		{
			Point3d pt1,pt2;
			pt1 = ptValley[0];
			vyView.vis(pt1,i);
			vxView = vyView.crossProduct(adc.vecLine());
			adc.vecSide().vis(pt1,111);
			vzView = -vyView.crossProduct(adc.vecSide());	vzView.normalize();
			vxView = vyView.crossProduct(vzView);
			vzView.vis(pt1 ,i);
						
			Vector3d vxSide = adc.vecSide().crossProduct(vzView);
			Plane pn = bm.quader().plFaceD(bm.vecD(vxSide));
			pt2 = Line(pt1,vxView).intersect(pn,0);
			
			vxSide.vis(pt1,i);
			
			DimRequestLinear dr(strParentKey,pt1, pt2,-vyView);
			dr.addAllowedView(vzView, TRUE); 
			addDimRequest(dr);						/*
			vxSide.normalize();						vxSide.vis(ptX,2);
			vx = -vxSide.crossProduct(vn);			vx.vis(ptX,i);
			vy = adc.vecN1();						vy.vis(ptX,3);
			vzView = vx;								vzView.vis(ptX,150);
		
			
			
			PLine pl[0], plCirc(vzView);
			ptG.append(Line(ptX,vxSide).intersect(pn,0));
			ptG.append(Line(ptX,vn).intersect(pn,0));
			Vector3d vt = (ptG[0]+ptG[1])/2-ptX; vt.normalize();	
			ptG.append(Line(ptX,vt).intersect(pn,bm.quader().dD(vxSide)));
			ptG[0].vis(1);
			ptG[1].vis(2);
			ptG[2].vis(3);

	
			// compose saw depth dimline
			if(1)
			{
				
				/*
				Point3d ptDepth[0];
				ptDepth.append(ptX);
				ptDepth.append(ptG[1]);
				for (int p = 0; p < ptDepth.length(); p++)
				{	
					// compose a dimrequest
					DimRequestPoint dr(strParentKey, ptDepth[p], vn, vn.crossProduct(vzView));
					dr.setStereotype("CutDepth");
					dr.addAllowedView(vzView, TRUE); 
					dr.addAllowedView(_ZW, TRUE); 
					dr.vis(nDebugColorCounter++); // visualize for debugging 
					addDimRequest(dr); // append to shop draw engine collector
				}*/
	
			//}
			vyView = adc.vecN2();
		}		
	}







#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`&3`6@#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#W^BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`*]]?6^G6<EU=2>7"F`2%+$DD
M!551DLQ)`"@$DD``DUEMXHL;)[6WUB2/3KRX1Y?(=]XA0*[@RR*-B'9&YY.,
MHX5G"DUS?B#Q7;Q:/!XAN+:>^M'V2Z-I-NI:2]<LHCGD`!PNYX]H(^0LC$&5
MD1/$/&OB+Q/J_A&RM-6NKK(=WNFBN@;9RSC:K'.URQ5)50$A$8NA,;JL2<DM
MP/J>POK?4].MK^SD\RUNHDFA?:1N1@"IP>1D$=:L5X_\"M:O]4BUF&]NH)4A
MBLVMX()Y)$M(F5U2``L5&U(U/&6^;YV+@A?8*8!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%</XJ\3Z7;Z=J-YK,_E>';"4V\L:_,^IS@9
M,*=FC!RK+GYF5U?:B.'T/$.N6\7V^&XO_P"S]*T^))=3OU<A@&SM@C9>5D(P
M6(^<*\>P;I%9/(KK7M6\47ZW6FZ9'96Q2*WTC3GD,0AMD^;S7V`^626A?"D`
M(B'B3[+(9G-07,P$DNO$GBS4KV>YMX+6\O)5(AD8RK8V^UH]K@J,LNU@4)PS
MS2+\@%U&W0:IX2M+WP=/H04SMY;O#-=R,[_:#N;S6?KN+L22/4C&#BK^@Z,F
MAZ=]G$SSS.WF33,`N]]H7Y5'"*%5555X55`K3KP,1BI5)W6RV-5&R/'_`(,^
M+!X<\?C3IHIX++60L3)*,LC$YMW+!<L3O*Y^4'S0>@%?4E?-&O65M8:S;ZC'
MI<>J7UCJTEM);RVOVI)H)_WNXP;AN*/=(B_,,L5R?F4#Z/L+G[9IUM=;H&\Z
M)),V\OFQG(!^1\#<O/#8&1S@5[E&HJD%)&;5BQ1116H@HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`K#UW56@=+"UN8[>1D,UY=MMQ86P5B9CN^4$E=J[N
M,[FPZQN*L:WJ4UG;_9M/6.75[E'%G"X)7<!]^3!!$2DJ6/N`,LRJ?)/$WB2.
M^EU7PSI;W0TZW>1-2OYE/F:K>@JAA8KAA$"5$A09(V0QA=\2NFTE=@9NL>)'
M\5/%::#;M;>'[1F&FF1"\M_.Y='G=6(+H5-P`KL/,<L9-R+-Y?1^'=$ETJ*:
MXO;C[1J-U@SNK,8TP6(1-Q)P"[DLV6=F9F)+55\,^')=-<W]]<S37;Q^6B.$
M18$.W("1@*"=B#`R$5$C4E4!/25X6,Q3JOECL:QC8*AGG$`C58Y)IY7\N&"(
M`O*Y!(50<#H"220``22`"0MQ<16L)EE8A00`%4LS$G`50.68D@`#))(`R371
M^&-!GM)Y=7U%`E]<1+%';Y#?98@2=NX9^=B07VG;\J`;M@=L\+AG6EKL@D[#
MO#WA2'3ENKO41'<ZA?/#)<`L7BB\HYB2,-T",2V[`)8EL+D*O2445]#&*BE%
M;&04444P"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*IZEJ4.F6ZR2+)+)(XC@M
MX@#)/(02$0$@9P"220``68A02)+Z^M].LY+JZD\N%,`D*6))("JJC)9B2`%`
M))(`!)KS?Q;XDU#1]062./R-;O[5CDA9UT/3XVW2W$B@G=(<Y(7Y&:-$!<Q@
MR`%;Q%KUQ87UYHGV_P"SZE/#]JUG5+9PTD$1+F*RMV.`L@3=AW"*J"2<@$N1
MA^%?"QMI+?4KS=&\2XM[:,R1Q1C#`8C)X`#R;=P+GS)'D.^0JE;0O#"W\\=[
M<S7+V$-Y]LM8WG)\V0$XF<AB)'.=S2G.]L!,1(OF=U7BXW%\WN0>AI&/5A3)
M98[>%YII$CBC4L[NP"JHY))/04^K7AS2FUN^@U:=`=)@&^U1QQ<RY!6<#^XN
M#L)R&+;P!MC9N/#T)5I\J*;L6O#.ASW%_%KM_$\*QHRV5K*N&4-C,S@_=<@%
M57AE5GW<N53L***^CITXTXJ,=C)NX44458@HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"HYYX;6WEN+B6.&")"\DDC!510,DDG@`#G-25R>I:]#-;KJ;Q23:-"X
M:UAAMQ//JLR@NGDI@G8I7>K#!8IO!6--T@!G^(-:N8I['48X8QJ5PS6N@:9=
MAP7=RH>ZF0`L@1-QQ@%(RX8AI=B>90>&;?Q=J%Y/>7\VIZ:;K=+>-F,WTT9V
MM)E3AAD,J;3LCB.U09'=D?>Z7+XS\0WB7.L1ZJDD$:ZC?V1(M@Y)86T+9YCB
M&QE4<,[>9*6*K&>\M+6&QLX+2V39!!&L4:9)VJHP!D\G@5Y>-Q?+[E-ZEQCU
M9-113+>QN->OCIUHSQP1.AOKE25$:9#&)2,'S'7C@@HK;\@[`_ETJ4JLE&);
M=B33-*;Q)?*K(&T:WE871<?)=L`1Y(]5#8+G[N5\LALR!?0ZC@@AM;>*WMXH
MX8(D"1QQJ%5%`P``.``.,5)7T5"C&C#EB9-W"BBBMA!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%9>MSW<5OMMY8[.`H[W.HRL@6TB498@-P7(S@D;%P6;.`
MC@%?5-4FAN&^>2RT^S=&NKIHBS3,2-L$*X)<L2H+`'[P1,N28_)M<O-:\1ZN
M;"34();ZZ#)JEE:,'ATJU&0+9IU.2[N!YJKAI-@7=&J`FIXB\37/CJ:!K6YF
MBU&3]YI.DHA4V,1#`7MQ(1M60\,F-Q5&79\TBRKTOASP]9>&=+-E9(%5Y&FD
M(+8+G&<!B2%```&2<`9).2>#&8I4ERQW*C&Y8T;2+30=(MM,L@XM[=<+O;<Q
M))))/J22?3GC`J_15>Y>ZD*V6FQI+J=PK"VC<':".KOCI&N1N/N`,LR@^(E*
MI*RU;-=A7AO-2N&TK2WV7LD>6GVAEM$.0)6!X)R#M3^,@CA0[+Z%I^GVNEV,
M5E90B*"(':N2223DDD\LQ))+$DDDDDDU1\-:$/#VC1V373WERS&6YNY$56N)
M6ZL0.@Z*HYVJJKDXK7KZ'#894(VZ]3&3N%%%%=(@HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBHYS,MO*UO'').$)C21RBLV.`6`)`SWP<>AH`KZE)?);JFG0
MQO<2N$$DI_=P#!)D<9!8#'"KRQ(&5!+KXEXB\:P>+[:*UCO+FYL@XCTO3C;C
MS]:EC(#7,PVB-(00VT,-A9&9E81F*M/Q9XMEU309+?[=<7.AAFAENK.V)DUF
M8N%,4"(RD6J,ZH[[P7^6,.2Q9F^&=!N+-SJ>I'9>R1^7':HP,=K&=OR_*`K.
M0B`L`%`140*B**Y,5B51CY_U_7](J*N3>&O#O]BK=W=RZ2ZGJ#B2\DCSLR,X
M5<\G&3EV)=R2S$DUO45%<7$5K"996(4$`!5+,Q)P%4#EF)(``R22`,DUX$I2
MJ2N]6S782><0"-5CDFGE?RX8(@"\KD$A5!P.@)))``!)(`)'8>&M#.CZ>'NO
M+DU6X1&O9T)(9P/N(2`1&I+!1CN2<LS$U?"VA2V41U+4H@-5G#+M+!OLT);*
MQ+C@'`4N03EQ]XJJ`=)7NX/"JC'FENS*4KA1117:2%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%>9>*?%5VTVH:-::N\4$;&2^U*%5B:&,EU6VM,GYI3Y
M,F^9B5BV2L2NW;'L>,O%TUE-_8FC31Q:E(C//>R1^9'8Q@H"0O\`RUG)EB"0
MC))D0G`(W<#8^&[>YUGS[:>9M#MI5EMY'F+RZA-\KM/(^`2ID4-W\QE5LF-(
ME7GQ&(C16NXTKC?"OA^426^IW<#6<$"[;#3P"GE+AAOD7)PV'?"$MLWL6+R/
M(Y[&BBOGJE2527-(V2L,EECMX7FFD2.*-2SN[`*JCDDD]!6UX5T5Y3'K>IP2
M)<DO]CMI5V_9X\E0Y!Y\QUY.0"BMLP#O+YW@ZR7Q(L>O7=O,FGI*&TZ"9-HN
M`,%;EAUQG[BD#&-_)*;.^KV,%A/9_O)[_D9RE?1!1117HD!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!7)^-?&:^&;>&ULXXY]6NW6.%9=P@MP0Q\ZX8#
MY(E5)&/<B-\<*S+8\9^,['P;I:3SQR75_<OY-AI\',MU*<`*H`)QDC)P<9'!
M)`/F,=DVO:?&[:E<OJ]VYN=0NX-JQVA=U?RXC\V\@*HC;<PVB*7)"6P&-:M&
ME&\AI7%70(M0NK5;;4KJ[M49YM3N;F`(;N=G9WC5"/W:YDD#IC"AFC&&>XSU
MM,BBCMX4AAC2.*-0J(B@*JC@``=!3Z^=JU95'>3-4K!6;HMG<>.=15X&\OPM
M:R_OK@J#_:;J>8D!X,`(P[?Q\J.-QJ2RMYO%]_=:7IUU)!8VK^3J-_`Q61&*
M-B.!BC*9`0N\G[@88^8_+Z-I6E6.AZ7;Z9IEM';6=NFR*).BC^9).22>222<
MDUZ6!PG_`"\J+T_S)E+HBY1117K&84444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`5C^)_$^E^$=#FU?5Y_*MX^%5>7E<]$0=V.#^1)(`)%S5=5L=#TNXU/4
M[F.VL[=-\LK]%'\R2<``<DD`9)KQ>+Q!=^,=8O-5O(IH;:0*NCZ:&*7!3]VX
MD>096)/E$AP"X\V)@2RVK5G4J1IQYI#2N)!/>^*;6]N-41X==N[B01VV=Z65
MOAE3SMRX8KO=-@QN*NA"E[O/3:=!%9V@LXC,_P!G^1Y)E.Z5B`S.6P`[,6R6
M'5BW?-9VBV<NFK'IT$L4ZP<WMT516>0KQ&J)C9A=F`>%01JH/5=RO`Q-:526
MKT-4K!6-<ZC+JFOKX5T2[ABUB6+S99I(GD2TBR,L0H(WX.55BJDXR1E0S=:U
MI(+NVT.SED;6M1#+:QPQ^8Z?*3YFWIQ@XW$*2/F95#.O;>`_!EKX,T!+<`2Z
MI<@2ZE>,Y=[B<C+'<0"5!)VC`X.3R23T8+">T_>3V_,F4K:(U?#F@6/A;P_9
MZ+IJR"TM4*IYC;F8DEF8GU+$GC`YX`'%:E%%>V9A1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!4<\\-K;RW%Q+'#!$A>221@JHH&223P`!SFI*\?\`$WC?
M2O$WVZ"+6Y+/2+*Y,?V^W!V?NU1WF5MIWOEA''M&U&*R;B[6ZF9244Y,#.U[
MQB/$.O7LVH"YM/#]D\D%I"]L?M-[(08ML<+#`9I/,&9!\ZHT>T*+D&6RT^:P
MOIK6"XD.I7X,]S.9#*MG"'.U%W#YF)=\,XR[>;(VX@J:MIIT=M>6E_%#(=0O
M%VZ?!=H,6$7E@/(Z*%PV%4,``%S'"I5`#74V5E'8PE$9W=VWRS2$%Y7.`68C
MOP!@8```````\3%8GG>FW;^OZ^1K%6'VMK#96R6]NFR-<X&2223DDD\DDDDD
M\DDD\FL'Q3XL@T%K6P@V3:O?.L5K`5=PI9MH=U0%BH/9068C`'4BWXC\26?A
MNRCDN&C:YG?RK:!I5C\US@<LQPBC(W.>%'X`Z_@'P1-;ZK+XMU\_:=7N(ECM
M_,0K]F3YMWEH<&,,&``8;\`EMK2/&JP>%=:7//X?S"4K%_X?>!QX:6\U;4"]
MSKFHL&FN9]IE2/:N(\J=JC(+%5X&0NYPBL>WHHKW4DE9&04444P"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`***X+Q9XWM(-2N?#]M<2?:84#720,RRMG9MC5E
M!,8/F)F3&X[@D(>4_(-V`SO%GC>&\U>70[0VLMA;W#6VH22S`Q*P0,?."\F(
M;CF,8,GE3!VCCBD+\;8Z7I4<5IJUHES=6GG8TJTN0(_.E:1R)R@10B#>[(JK
MMC3?(%W.P#7TK0;QKK5D9KO2[5C&\=O"L<%ZZL"L%O&``+<2D[4#'S96RQ;:
M&;K[*RD68WMZR/>NNWY"2D"'!V)GMP,M@%B`3@!57QL7BN;X;V_K^O+UVTC$
M?8V/V7S)II//O)L&:<KC=C.%4<[4&3A<GJ226+,8=<URP\.Z5+J.HR[(4X51
MRTC=E4=R?\2<`$U<NKJ&RMGN+A]D:XR<$DDG```Y))(``Y)(`Y-8/AWP[+\2
MIDU;5HP/#P!^SVV0RL",$DCAI2"06&1$"54F4LT/-AL/*O/7;J-NQI>#?"%S
MX@UBS\7>(5C;[._FV%NK;XH^"!L[,!D,9<9=U4IMC16E]6HHKZ",5%<L=C(*
M***H`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBN;\5^*X?#]N883')J#IN5&
MQMB7#'>^2HQA'(!9<[&)9$222,`S_&_CFV\.$:>DLB7;I')-)&$+6\,DGEAQ
MYA"9+9&YR(TZN22D<GFL^EZ-KU]/*+AX8;5=VHNA:.&'<I,D`=U#M*RA//F<
MB0A0IVAV5&J+/QD]G-'/<PZK-`EY<-'RUL#C;++(8U\RY8%Q%PJ1(Q:-0%4O
MN:-86EQ:6WV:!(-'M6Q96R_=D*L<3,?X@2-R=0<AR2Q79Y>+Q5_=BVK?U_PW
MW^MQB6=*M/M$=K?SV_V=$C'V.RV;!:H5P,KVDVG!_NC*K_$SZ]Z)-/TS^T[B
M,+8@_/,T\,:H.0,F1U'+`*.>K#H,D%:WABZOI]1N+:W"+8VK@73R#EI&C#!$
M'!SM:-BQXP0`&+$Q\.&IJM5Y9+0INR.>UOP-K6M^*+6PG,8\.1H9I)<J0\@*
M[0R')<@[\(1Y8(1V,G,5>CV%C;Z9IUM86<?EVMK$D,*;B=J*`%&3R<`#K5BB
MO?ITXTX\L%9&;=PHHHJQ!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%4]2U*'
M3+=9)%DEDD<1P6\0!DGD()"("0,X!))(``+,0H)`!'J>I_8?*M[>'[3J%QD6
M]L&V[L8W.S8.R-<C<V#C(`#,RJWA7C/4=)U2Y>6UO&UW7+YOLMI';*1'=&,D
M^8XD!46L<F2J(2CF+=(\IW&/?\;>(])2TU)+W5);O4KB1+&\T[2@X^TLAW)9
M1S8YC7S'\UE&\F3!*`K%7.>#O#6H6EU>?;KV47]Q'&=0:"3:D*X^2WC"?*K!
M0,D8V(RK&!NWCBQ-=137;\?^!W^XI(W=&TJ*6TDT]4*V,4A^VL9#*U_<D`R%
MY"!O0,2K'`+,I4A54JW44R**.WA2&&-(XHU"HB*`JJ.``!T%,BF:ZUF'1[(P
MR:A+$9RDC?+#$"%,K@$$J"0`H(+$XRHW.OBI2K348]339$FG[M8UF;2K":,2
MVR(]Y/E6^RJ^=N%.0TC`-M!&T8W-D823OK&QM].LX[6UC\N%,D`L6)))+,S'
M)9B226)))))))JMHNB66@V+6ME$%\R5IYY2JAYY6.7D?:`-Q/H``,````#1K
MZ##T(T8<J,F[A1116X@HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBHYYX;6WE
MN+B6.&")"\DDC!510,DDG@`#G-`$=]?6^G6<EU=2>7"F`2%+$DD!551DLQ)`
M"@$DD``DUYKXQU:PM;2_U?5]>DTJ^A1(&M+&X5KJSB='*Q+AB!/+N#,<%<1I
MCF)9JNZ]J^@:O;75]K>J0VEG;VLQM[0RKYRKO$;W$L1SAMRF)8RI.'D1P3(T
M2>0V&A)XDU1=:*QS:=/<N^DZ>Y=]^YQYL]QN)9RO\>YOG90@;;Y8;EKUE%.-
M[>?Z>OY+4I(N^&/#%V==AU">)["[:%VLK0'<-*M"2`",<RMN8*&&"?,=MS`K
M7IEK:PV5LEO;ILC7.!DDDDY))/)))))/)))/)IEE91V,)1&=W=M\LTA!>5S@
M%F([\`8&```````*NOZU#H&E/>2B-G+K%#&\R1"21CA1N<@*.Y)Z*">U>)4J
M2K321HE836]8BTR".%)H5U"[)BLHI,GS),?W1\S`<9"Y8\*H9F53UOA#P'I_
MA2:ZU`W$VHZU>@?:M1N0-[<#*H!PD>1D*,]@20JXQ/AWX(FMY$\8>)3]H\1W
ML0:.-D*KIT3#(B16Y5L$AB>1DCNQ;T:O:PF&5".N[,Y2N%%%%=9(4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`5PFIZ_X>\17$EM=:L;6RML2P%;I81=LH
M$C.I(^ZB`,&#9`D$H"_N)3LZW<V5S<"SU.Y-KI@E2&2.=1&FH3.,I`K,077'
M+*!A\A=Q"R(?&?&>HZ1\1?%MVMI?M'IUI!';W=U;1,3*%EW!`^"'#,V$10-[
MAF.X1QAL*U905EO^7]=.XTC%O;/2?&.MWM]I88Z#%.!%I\4<D1OIU3;'&'8G
M``5L``+%$5P%W2;?3]+TN/38<#8\[*JNZH$7:O"HB_P(N2%4=,DDDEB:GAW1
MH]-L+=VM4MYA"$2W4@K:H<$QJ><G/+/U=AD\!0NC?W]II=A-?7TZ06T*[I)'
MZ`?U/8`<DG`KPZ]9U'RK8U2L1:MJMMHVG37MUYC)&C,(XEW.^U2Q"CO\JL3V
M`!)(`)!X)\$W^KZK!XQ\8V^RZ3YM+TEN5L5ZAW!ZRG@\_=X)P0`E'P=X=U#Q
MSJ]EXLUR.:RT.TE6XT?3B=KSN.5N)<=NZCO_`+N3)[!7JX/"*DN:7Q?D9RE<
M****[B0HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`K/U34/[,$5Y<W=C9Z
M7%N:[N+J3;C.%15S@#+-]XGL%"G=E;$TUPMY;116OF0ON,TQD"B(`<`#DLQ)
M&!@#`8D@A5;R3XD>+8K^UM?#^BWUSJ%Y-.MQYEJ`Q"ON>)%=0(T8C#(S@[4C
M,O+JA.56JJ:\W_7W#2N9/Q$UO1]>\16/AS2?(5=)BDAN3#'M2VA8*'7>"%2-
M53]Y@AB-L:D;Y,7_``IX=M-,L(6CMGABB9C;0R##`'*^<^<$RNO)R`44[`%P
MVZMX4T.%;.*1HHA;1;/*6')BG90&\P$\F-79A&#U(,I+LX8=?7AXBNY>[?\`
MK^ONV-$ADLL=O"\TTB1Q1J6=W8!54<DDGH*YOPMIEY\1O%D&O.)8O!^G>9'!
M%-E1J4I5D9MHP?+PQ!W9!`*X^9PJ:):7'Q+\5S+!?26_A;19XV>:T=T:_N!\
MP59!C"H0"=IS]TC[RLOM$$$-K;Q6]O%'#!$@2..-0JHH&``!P`!QBN_!83D_
M>3W_`")E*^A)1117I$!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!5>ZFN
M(O(%M:^>TDJHY,@18DZLY/4X`P``<L5!P,LMBN&^(?B73+#2FLUO(5U4R&.V
MVM\\,OEY9B1\T2B.0EY`598W)!!*U%2HJ:NQI7.=\=>*3#!K&D1WGVF]OCLA
M\L^:BQ1N0RB%6QC/[KYVS-,2C*(P%'.>%M`,L<BWD)"_,;LF;SC/*S'?$TF!
MNQM0RL,B1_DR$C\NJGAG0+IM3G$[_*>9)T0QRH`H5!C@1,Z-\J*,P1`*-K2E
MJ]"BBCMX4AAC2.*-0J(B@*JC@``=!7BXG$-MJ_\`7]?YFB0^L;4-#U#QK??\
M(_9S36>EH5;5;^)ESL(/^C)U_>,"&/0*I!.X.%-F\75M2OHM&T)42[F7?/>R
M`-'8Q9QYC+GYG/(1>C%6).%:N_\`#WA[3_#&DIIVG(^S<9)9I6W2SR'[TDC?
MQ.>Y^@&``!I@,+S-59[=!2ET+.E:58Z'I=OIFF6T=M9VZ;(HDZ*/YDDY))Y)
M))R35RBBO9,PHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHK'\2>(+'P_
MI5Q<75_;6;K`\J/.-P`7`W;`0S@,Z#`.26`')%3*2@N9@9OC;Q3#X>TMPEY'
M%=,44J@$EP`^X*(8L'?(Q0JH;Y1AF.0A4^,Z9HE[>:];7/VY9I)%\R6:--X5
M<NV]-^<Q!_N%OFEE+3-O"#++O3)_$E[]IFN+FXN;R=L"8;&6(D+(K`8.X+M\
MY@5`VK;H5'"^C65E'8PE$9W=VWRS2$%Y7.`68COP!@8```````\C%8E]&:10
M^UM8;*V2WMTV1KG`R222<DDGDDDDDGDDDGDU7U&?4,P6.CVB76J7;%(4D;;'
M&!]Z60]1&N1G')+*HY84:KJ$EA!$+:SFOKVYE$%I:PCYII2"0">BJ`K$L>`%
M)KJ/"'A`Z$9=4U2:.]\07:!;BY4$)$F<B&$'E8P?Q8_,W8#+!X5UI<\MOS'*
M5BWX4\*6OA>QE597N]1NF$E]?RJ!)<R`8''\*#HJ#A1[DD[]%%>ZDDK(R"BB
MBF`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1156^O!8I%-(85@,JI(\LNS;N^
M50O!W,7**`2/O=<@`IM)78$6I:K#I.R6[EMH;5E?,DT^P[U&X``C!&Q9&)R,
M!.A&2/!M:N3XJU2\U>&>YO$E?&GQN#$RMM;RR./]806,7&V*-C,XW.Q>_P"+
M]?T[QAXD#Q7<4]A;1;(X65FCN"L@W2$`_O(0YC540`S2J`<K&I78\-Z&FFVW
MVNXBVZC<YEGW;28V<AG7*\$DXW,/O$#`"JBKY6)Q-]5MV-$BWHVCPZ/9I"A\
MR41I&TAS]U1A44$DA%&0!D]222Q9C>O+VQT?Q+:Z;K-[96=K/;&X%Y<77DHX
MSC;$S(4=@=NY2RD!U(W<@+++';PO--(D<4:EG=V`55')))Z"L718]2\3>(M4
MBT:--.C=4MM0UA;=5NK=%'S0QR8W><X\L%3D0JBDXD;8F&"IJM4;FKCD[+0T
MOA_X7UB+Q7J.L>(+FPU06Q>UL)XYF=K,AOWBJ/)CC=B"%:1<$&,I@?,%]/J.
M"%;:WB@0R%(T"*9)&=B`,<LQ)8^Y))[U)7N1BHJR5C(****8!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%1SSPVMO+<7$L<,$2%Y))&"JB@9))/``'.:DH`KW
M]U]BLI+IF@6.+#RO/+Y:)&#\[%L'HNX^A(P2,Y'CWQ)\16.OW\=A'<.;&QF:
MWN_++JLLSJ<Q>:,J@5%D,SXW(A*@_.X.G\1/%-GK-LNDZ5J#D0B.^N9[/YV$
M9'[I8R#M,TC,OE@YQ]\`,$-87AK0X9/+NI(HELK;"6$,.3#M&&WJ3RPW]&(^
M=E\PY'E"/S,3B4_A>B_'^O\`@]BTBYX=T;9MU*\C_P!(/RV\9B\M88URJ%4_
M@RI.%/**Q7[QD9^CHKD;T7'CSQ0G@_2;F>/38LG7;VV4'RDQ\L(<G&YB"I`!
M_$*ZUYM.G/$5++_ABV[(O6*77Q`U9K#3,IX>@`>?5X+@!O/5_E6+;SO4KN!R
MN#L<[DPLWK&E:58Z'I=OIFF6T=M9VZ;(HDZ*/YDDY))Y)))R31I6E6.AZ7;Z
M9IEM';6=NFR*).BC^9).22>222<DU<KZ"C2C2CRQ,F[A1116H@HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`KR_P`:SV&@6M_X?BU]QJ'B"9KE+:[$9@LX
M@2\TA5%7$956^5R1(V=VX-*3ZA7)WFF"P\07VJ)X-M-1-T\;-=6T\;7;L@CV
M[EF"*B*8E(VR'YE5MN22)DKQ:`\M\/Z)%J,KB2*;^S()';$Q)>ZF+,KO*3@L
MY`!?(_C\KY=DJOW5<+9ZSXF\(3R6?C+1;BWTB),P:I#9J(XTW%4$JP%HTS\J
MA5/R_*.0=U=)&^N^)]'E/AC3Y[:9I;BU^UZG$(8X)(V0;MA)=E(,@!"DJ\>U
MEQDCQ*N%KSJ<MO\`+^OQ-5)6*&MZWJ%UJT?A?PO$ESK]PNYW;_56,?&993SC
MJ,#GJ.#E5;TWPCX7L?!WAJTT>PCC`B0&:54VF>7`W2-R3DD=,G`P!P!7/?"W
MP!<>!M)OFU.ZCN]8U&?S;J>-W8$#.U<M]X\LQ;`.7(YP#7>UZN'P\:$;+?J9
MMW"BBBN@04444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!4<$$
M-K;Q6]O%'#!$@2..-0JHH&``!P`!QBI**`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
6HHHH`****`"BBB@`HHHH`****`/_V8HH
`

#End
