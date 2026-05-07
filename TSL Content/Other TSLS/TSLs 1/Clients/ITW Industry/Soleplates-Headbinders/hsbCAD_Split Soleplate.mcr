#Version 8
#BeginDescription
Description:
This TSL allow you split the headbinder, the Angle Plates and the SolePlate of multiple elements.
To insert it just select an element or elements and set Max Length, all the headbinders, angle plates and soleplate are going to be split with this size if they are longer.

V: 1.3 Split the Soleplate  Date: 30/April/2008  Author: Alberto Jena (aj@hsb-cad.com)
V: 1.2 Apply TSL to angled walls  Date: 5/Jun/2007  Author: Roberto Hallo (rh@hsb-cad.com)
V: 1.1 Fix bug  Date: 9/Jun/2006  Author: Alberto Jena (aj@hsb-cad.com)
V: 1.0 initial version  Date: 24/May/2006  Author: Alberto Jena (aj@hsb-cad.com)





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
Unit(1,"inch");

//PropDouble dLenMax(0, U(90), T("Horizontal Top Length Max"));
//PropDouble dLenHorBot(1, U(100), T("Horizontal Bottom Length Max"));
PropDouble dLenMax(0, U(90), T("Max Length"));
PropDouble dLenMin (1, U(80), T("Min Length"));

PropDouble dLenMaxAnglL(2, U(90), T("Max Length Angled Headbinder"));
PropDouble dLenMinAnglL (3, U(80), T("Min Length Angled Headbinder"));


if( _bOnInsert ){
	showDialogOnce();
	PrEntity ssE(T("Select elements"),Element());
	if( ssE.go() ){
		Element elem[0];
		elem = ssE.elementSet();
		for( int i = 0; i < elem.length(); i++ )
		{
			Element el = (Element)elem[i]; // cast the entity to a element    
			_Element.append(el);
		}
	}
	return;
}
	
if( _Element.length() == 0 ){ eraseInstance(); return; }

_Pt0= _Element[0].ptOrg();

// draw something
Display dp(1);
LineSeg seg(_Pt0, _Pt0-_Element[0].vecX()*U(10)-_Element[0].vecY()*U(10));
dp.draw(seg);
	
double nMaxLen=	dLenMax, nMinLen=dLenMin, nMaxLenAL = dLenMaxAnglL, nMinLenAL = dLenMinAnglL;

for (int k=0; k<_Element.length(); k++)
{
	
	Element el = _Element[k];

	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();
	
	Beam arBm[]=el.beam();
	if(arBm.length()<1)
		return;

	Beam arBmHor[] = vy.filterBeamsPerpendicularSort(arBm);
	Beam bmTop;
	Beam bmSolePlate[0];
	int max=0;
	for (int i=0; i<arBmHor.length(); i++)
	{
		String strBmName=arBmHor[i].name();
		strBmName.makeUpper();
		if (strBmName=="SOLEPLATE")
			bmSolePlate.append(arBmHor[i]);
		
		if(abs(vy.dotProduct(arBmHor[i].ptCen()-el.ptOrg()))>max)
		{
			max=abs(vy.dotProduct(arBmHor[i].ptCen()-el.ptOrg()));
			bmTop=arBmHor[i];
		}
	}
	Body bdbmTop (bmTop.ptCen(), bmTop.vecX(), bmTop.vecY(), bmTop.vecZ(), U(10), bmTop.dD(bmTop.vecY())*2, bmTop.dD(bmTop.vecZ())*2, 0, 0, 0);
	bdbmTop.vis(2);
	
	int count=0;

	for (int i=0; i<arBmHor.length(); i++)
		if (bdbmTop.hasIntersection(arBmHor[i].envelopeBody()))
			count++;
	
	//Split the head Binder
	if (nMaxLen>0 && count>=2)
	{
		double dBLen=bmTop.solidLength();
		if (dBLen>nMaxLen)
		{
			Point3d ptExt[]=bmTop.envelopeBody().extremeVertices(vx);
			bmTop.ptCen().vis(2);
			bmTop.vecX().vis(bmTop.ptCen(),2);
			double nBeamHLen=dBLen;
			int numberOfSplits=nBeamHLen / nMaxLen;
			Line ln (bmTop.ptCen(), vx);
			Beam BRes=bmTop;
			Beam BRes1;
			if (bmTop.vecX().dotProduct(vx)>0.999)
			{
				for (int j=1; j<=numberOfSplits; j++)
				{
					double dBresLength = BRes.solidLength();
					if (dBresLength-nMaxLen>U(1,"mm"))
					{
						if (dBresLength-nMaxLen>nMinLen)
						{
							Point3d ptCut = ptExt[0]+vx*(nMaxLen*j);
							ptCut = ln.closestPointTo(ptCut);
							BRes1=BRes.dbSplit(ptCut,ptCut);
							BRes=BRes1;
							//BRes.setColor(j+1);
						}
						else
						{
							Point3d ptCut = ptExt[0]+vx*(nMaxLen*(j-1)+(dBresLength-nMinLen));
							ptCut = ln.closestPointTo(ptCut);
							BRes1=BRes.dbSplit(ptCut,ptCut);
							BRes=BRes1;
						}
					}
				}
			}
			else
			{
				for (int j=1; j<=numberOfSplits; j++)
				{
					if (BRes.solidLength()-dLenMax>U(1,"mm"))
					{
						Point3d ptCut = ptExt[0]+vx*nMaxLen*j;
						ptCut = ln.closestPointTo(ptCut);
						BRes.dbSplit(ptCut, ptCut);
					}
				}
			}
		}
	}
	else
	{
		if (nMaxLen<0)
			reportMessage("\n"+T("The Max Length is not valid"));
		else
			reportMessage("\n"+T("The wall doesn't have a headbinder and a top plate"));
	}
	
		//Split the head Binder
	for (int e=0; e<bmSolePlate.length(); e++)
	{
		if (nMaxLen>0)
		{
			Beam bmToSplit=bmSolePlate[e];
			double dBLen=bmToSplit.solidLength();
			if (dBLen>nMaxLen)
			{
				Point3d ptExt[]=bmToSplit.envelopeBody().extremeVertices(vx);
				bmToSplit.ptCen().vis(2);
				bmToSplit.vecX().vis(bmToSplit.ptCen(),2);
				double nBeamHLen=dBLen;
				int numberOfSplits=nBeamHLen / nMaxLen;
				Line ln (bmToSplit.ptCen(), vx);
				Beam BRes=bmToSplit;
				Beam BRes1;
				if (bmToSplit.vecX().dotProduct(vx)>0.999)
				{
					for (int j=1; j<=numberOfSplits; j++)
					{
						double dBresLength = BRes.solidLength();
						if (dBresLength-nMaxLen>U(1,"mm"))
						{
							if (dBresLength-nMaxLen>nMinLen)
							{
								Point3d ptCut = ptExt[0]+vx*(nMaxLen*j);
								ptCut = ln.closestPointTo(ptCut);
								BRes1=BRes.dbSplit(ptCut,ptCut);
								BRes=BRes1;
								//BRes.setColor(j+1);
							}
							else
							{
								Point3d ptCut = ptExt[0]+vx*(nMaxLen*(j-1)+(dBresLength-nMinLen));
								ptCut = ln.closestPointTo(ptCut);
								BRes1=BRes.dbSplit(ptCut,ptCut);
								BRes=BRes1;
							}
						}
					}
				}
				else
				{
					for (int j=1; j<=numberOfSplits; j++)
					{
						if (BRes.solidLength()-dLenMax>U(1,"mm"))
						{
							Point3d ptCut = ptExt[0]+vx*nMaxLen*j;
							ptCut = ln.closestPointTo(ptCut);
							BRes.dbSplit(ptCut, ptCut);
						}
					}
				}
			}
		}
		else
		{
			if (nMaxLen<0)
				reportMessage("\n"+T("The Max Length is not valid"));
			else
				reportMessage("\n"+T("The wall doesn't have a soleplate"));
		}
	}
	
	//Split the Angle Plates
	Beam arBmLAngl [0];
	for(int j=0; j<arBm.length();j++ )
	{
		if(arBm[j].type() == _kSFAngledTPLeft || arBm[j].type() == _kSFAngledTPRight)			arBmLAngl.append(arBm[j]);
					
	}
		
	for(int j=0; j<arBmLAngl.length();j++ )
	{

		if (nMaxLenAL>0)
		{
			double dBLen=arBmLAngl[j].solidLength();
			if (dBLen>nMaxLenAL)
			{
				Vector3d vecBmX = arBmLAngl[j].vecX();
				
				if(vecBmX.dotProduct(vx)<0)	vecBmX = - vecBmX ;

				Point3d ptExt[]=arBmLAngl[j].envelopeBody().extremeVertices(vecBmX);
				arBmLAngl[j].ptCen().vis(2);
				arBmLAngl[j].vecX().vis(arBmLAngl[j].ptCen(),2);
				double nBeamHLen=dBLen;
				int numberOfSplits=nBeamHLen / nMaxLenAL;
				Line ln (arBmLAngl[j].ptCen(), vecBmX);
				Beam BRes=arBmLAngl[j];
				Beam BRes1;
				if (arBmLAngl[j].vecX().dotProduct(vecBmX)>0.999)
				{
					for (int j=1; j<=numberOfSplits; j++)
					{
						double dBresLength = BRes.solidLength();
						if (dBresLength-nMaxLenAL>U(1,"mm"))
						{
							if (dBresLength-nMaxLenAL>nMinLenAL)
							{
								Point3d ptCut = ptExt[0]+vecBmX*(nMaxLenAL*j);
								ptCut = ln.closestPointTo(ptCut);
								BRes1=BRes.dbSplit(ptCut,ptCut);
								BRes=BRes1;
							//BRes.setColor(j+1);
							}
							else
							{
								Point3d ptCut = ptExt[0]+vecBmX*(nMaxLenAL*(j-1)+(dBresLength-nMinLenAL));
								ptCut = ln.closestPointTo(ptCut);
								BRes1=BRes.dbSplit(ptCut,ptCut);
								BRes=BRes1;
							}
						}
					}
				}
				else
				{
					for (int j=1; j<=numberOfSplits; j++)
					{
						if (BRes.solidLength()-dLenMaxAnglL>U(1,"mm"))
						{
							Point3d ptCut = ptExt[0]+vecBmX*nMaxLenAL*j;
							ptCut = ln.closestPointTo(ptCut);
							BRes.dbSplit(ptCut, ptCut);
						}
					}
				}
			}
		
		}
		else
		{
			reportMessage("\n"+T("The Max Length is not valid"));
		}
		
	}
}
	

dLenMax.setReadOnly(TRUE);
dLenMin.setReadOnly(TRUE);
dLenMaxAnglL.setReadOnly(TRUE);
dLenMinAnglL.setReadOnly(TRUE);








#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`-"`^<#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#EJ***^^/T
MX*GL_P#7M_URD_\`0&J"I[/_`%[?]<I/_0&K#%?P)^C_`"(J_!+T9!1116Y8
M4444`%%%%`!1110`4444`%%%%`!112@%CP*!2DHJ\G9#)8TG@>"9!)#(,.C=
M&'^>_:N<O/!2W$X;3KB*WC.=RW+-M4_[)`/'L>>.ISQT_P`J_P"T?TI"2QY-
M<6*P5+$KWE9]^O\`7J>7BL#3QSNXV\]G]W^?R//9ITT>9H;.">.Z7[T]W$JR
M+W&Q.?+/(^;);@$%<D'+DD>:5Y979Y'8LSL<EB>I)[FO3+W3K/48]EW`KX&%
M<<.O7HWXDX.1GM7):EX3O+=VDL5-U!GA5YD4<<%>_P!5STR<5\YB<MJX?WMU
MW_S[?D?-8[*\1AM7K'NOU73^M3GJ***X3RPHHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@#U>BBBOOC]."I[/_7M_P!<I/\`T!J@J>S_`->W_7*3_P!`:L,5_`GZ
M/\B*OP2]&04445N6%%%%`!1110`4444`%%%%`!1C)P*=MP,MP/UH+8&%&!]>
M32OV,'6YM*2OY]%\_P#*_G8-H7[W7T%(6)&.@]!2446[CC1UYIN[_!>B_75^
M84444S8****`,S4]!LM4#,R""X)SY\:\GGG<N0&SD\]>G/:N-U30[W2<-.J/
M"QVK+&<J3C./4=^H&<'%>BT=592`58;64C(8=P1W'M7E8K*J57WJ?NO\#Q<;
MDE&O[U+W9?A]W^1Y117<:IX4MKQO-LF2TE[H0?+8YZ\9*]^`".G`KD+ZPNM-
MN/(NX3%)M#`$@@@]""."/I7SV(PU7#RY:B_R/E,5@ZV&ERU5;SZ,K4445SG,
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`'J]%%%??'Z<%3V?^O;_`*Y2?^@-4%3V?^O;_KE)
M_P"@-6&*_@3]'^1%7X)>C(****W+"BBB@`HHHH`**4`L>!2_*O7YC^E)LRG6
MC%\JU?9;_P#`^8@4D9Z#U-+D+]T<^II"23S246ON1[*53^*].RV^??\`!>0$
MY.31113.A*VB"BBB@`HHHH`****`"BBB@`IDT,5S`8+B))8CR4<9&<8R/0X[
MCFGT5,X1FN62NB)TX5(\LU='(ZEX0:-&ETZ5I0!GR)!\_;[I`PQZG&!Z#)KF
M'1XI&CD1D=2596&"".H(KU6JNH:=::I$([N/<1@+(N!(H'8-@\=>#QSZ\UX>
M*R?[5!_)_H_\_O/G,;D&\\,_D_T?^?WGF5%;>J>&;S3]TL(:ZME&3(BX*\<[
MER2`,=>G3G/%8E>#.$H2Y9*S/FJE.=.3A-6:"BBBI("BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***DA@FN9EA@B>65NB(I8GO
MT%`$=6]/TN^U28Q65L\S#J5&`O7J3P.AZUUVA^`)'83:P=B#!$$;Y8G/\1'`
M&!V.>>HQ7>6MK!8VL=M;1+'#&,*J]O\`/K7EXK-*5'W8>\_P^\\;&YU1P_NT
M_>E^'WG*Z5\/["WCW:D[74I'**2B+TZ8Y/?GCKTHKL**\.>98F3OS6/FYYMC
M)RYN>WH<W14DL+P,%<#D9!5@P(]B.#4=?MR:>J/Z*C*,ES1=T%3V?^O;_KE)
M_P"@-4%3V?\`KV_ZY2?^@-6&*_@3]'^1-7X)>C(****W+"BBG;>,L<"ANQ$Z
MD*?Q/^O)=1N,G`IVT+][\AUH+<848_G3:6K,K5*F_NK\?O6B^5WYIBELC&`!
MZ"DHHII6-H0C!6B@HHHH*"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@!0
M2""#@CH161J7AVQU-VE.ZWN6.6EC&0QXY93U/T(Y.3FM:BL*^&I5X\M17.?$
MX2CB8\M6-SS?4='OM+;_`$F$^63A9D^9&ZXY['C.#@^U4*]7ZJRD`JPVLI&0
MP[@CN/:N:U3PE#,OF:81#)WAD<E6XZ*3R#]3CGJ,5\]BLIJ4O>I^\OQ/E<;D
ME6C[]+WH_C_P?D<;14]W9W-C.8;J%XI.H##J,XR#W''4<5!7DGAA1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!16KH_AW4=<9C:1*(E.UII#A%
M.,X]3^`/49KT71/!^G:0JR2*MU=@Y\Z1>%Y!&U<D#&!SUZ\]JY,3C:.'7OO7
MMU.'%YA0PJ]]Z]EN<;HO@C4=0D22\1K2US\V_B1ASG"]NG?'7/->@Z5H6G:-
M'BSMU5\8:5N7;IG)_`'`X]JTJ*^<Q695:]TM(]O\SY/&YM7Q-XKW8]E^O]6"
MBBBO//+"BBB@#!BN9(E,>0\1.3&XRI]\=C[C!]Z?Y4-QS#(L<AZQ2'`_X"QX
MQ]<>G-5J*_>G#JM&?TK*@K\T'RO\_5=?P?9H5E9&*LI5E."",$&IK/\`U[?]
M<I/_`$!J5;MBHCG431@8&[[RC_9;J/8<CVJW:6UMMEG%V2JJ5VF/!&58'.3C
M/H`3GVYQRXRJH8>?/V:[[Z&%?$^RIOVRMYI-K73HM/G][,RE"D^P]34UQ"MM
M<RP[O,,;E,XQG!Q4)8MU/X5TQFIQ4H[,UC6E62=)63ZM-?<GK]]OF+D+TY/J
M132<G)HHJDK&L*2AKN^[W_KR6@4444S0****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@"&YM+:]B\JZMXYD[!QR.G0CD=!T/.*
MY34_",T1:7329X@/]4[#S!QSC@!OPYYQCO78T5PXK+Z.(U:M+NOZU/.QN5T,
M5JU:7=?KW/*G1XI&CD1D=2596&"".H(IM>DZCI%EJD;">)5F(PLZ##KTQG^]
MT`P>W3'6N-U7P[>:6C396>U!_P!:G\.3QN7J.WJ,D#)KYS%8"MAWJKKNCY+&
M997PKO)7CW7]:&11117$>>%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44Y$>618XT9W8A5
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
MBW;7=O>1F2WE60*=K`=4;NK#JI&>0>14U5;FP2XD$R2S6]P!M$L+8./0@Y5N
MIQN!QDXP>:VYX5/C5GW6WS7^7W-@6J*SOMMQ9_)?P22#M<6L#,K>Q0%G4]?4
M<#G)P"CZM5>L8MKNM5_7X@?*U%%%?JQP!6EH?_(0E_Z\[K_T1)6;6EH?_(0E
M_P"O.Z_]$254/B1,OA9FT445)04444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!72>'_&NK:$(
M+4W$]SI<<HD-F9WCV_>R8G4[H6(=^4(SDA@P)!YNBLZM*%6/)-70TVMCZ.T'
MQ=HOCV^A@TRUATVY9,20RW(#^9L+?*A`#1_*1O4E@>6C`.X7[BUDMG(<HR[W
M0/&P92RL589'<$$$=0>M?,5>C>$?BU?Z#'=6^I6-KJ2W>/-O)X]]SD8V%V)!
MF5/FPK$'G&]0!CYG&Y%*/O8;5=OZ_KR9M&KW/4:*;8:GHFK^&H-9M]7L8B<+
M<Q%BH@8[MID+$^5NV<!SC<=H=_E+330R6\S12H4D4X*FOGY1<)<LE9FI'111
M4@%%%%`!1110`4444`%%%%`!5VTU.YM8G@$LAMI%*/&LA4[3G.UARAYR"I!!
MP>U4J*&KC-R.^M$TN%5&HWMZI(E/EQ%]O)+E4"!@HXVHI<]E8U>N+2:U<K*A
M'HPY!_&N5J_9Z@D>I0WE]')<M&GEY\YERN3PX!`D`W,0'SM))&,G.,Z*>VG]
M?UM]S"YJ446\RWL-_<F.&TM[7,F]KD,OE8)RQ8*48!<L.5&1ACAL.=&C<HX(
M8=0:Y91<79E#:***0!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110!\BT445^NG`%:6A_\`(0E_Z\[K_P!$25FUI:'_`,A"7_KSNO\`
MT1)50^)$R^%F;1114E!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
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
M6EH?_(0E_P"O.Z_]$254/B1,OA9FT445)04444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`%[2M8O\`1+I[G3Y_
M*DDB:&0,BNDD;##(Z,"K*?0@C@'M7KGA[XJ:=JNF0:3J&GZ?IEW$X$,S2R)!
M(I=OW8;#F`+N4C(9`JL,(-I7Q6BN'%Y?0Q2_>+7OU_K^E8J,W'8^H[VSAMYX
MX[;4+2]\V`72""56<PGI)M!)V$_Q=*IUX9X4\<ZUX/G5].>"6!93-]FNHA)'
MYFQDWCNK;6(RI!(P#D<5['X>\:>&O%;7DESJGV"^<^9%9RVQ\PDX+(K*2)N6
MVH%57('(8\GY7&Y37PSNO>CW_P`_Z^]F\:BD:%%2&%_L\=R%+029"R;2!D$@
M@@\JP*D%2`P(((!%1UY984444`%%%%`!1110`4444`%%%%`$MO<SVDPEMY6C
MD'\2G'O6I8ZC;L;TSB9[FXR\8FNF,2R_,?O,&:-22HP,JN,A1SG&HI.*:L_Z
M_K_AAG3Q02S:?%>I#,L4F<K(F&0C@@XR.H/()4C!!(()CKGBR/"()X8YX0_F
M*D@^Y(`0'1AAD<9X92"/6NB2^&KZI`(EL[:*12)%>1E='R<%>")-V5&"4*X)
MRP(`YIT+:Q_K^OZNQW$HH#1.\RP7$%P()3#*T$@<)(.J$CHP[@\T5@TT[,84
M444`%%%%`'R+1117ZZ<`5I:'_P`A"7_KSNO_`$1)6;6EH?\`R$)?^O.Z_P#1
M$E5#XD3+X69M%%%24%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'?Z#\6/$%G'#I^K:C>7>G"
M4,TH96N8P=P;:S@K)D-]V0,.!C:0&'K.FZSX=\6W4<7AI[EI9(?,,,FWY'`!
M*,-V\8'\9!C+$*'R0#\SU/9WMWIUTEU8W4UM<QYV302%'7(P<$<C@D?C7CXS
M)J%?WJ?NR\MOZ_X>US2-1K<^E9[>:UE,<\;1N.S#K[CU%15P7A+XMVD$%U;^
M)M--U<7+,XO5E9$#EL_-&H*Q@DL7>-<MU*LV2?1K6VCU+1;#5K":%X+W*Q1B
M=69G`8L$Z%N$8@8#`?>52&`^5Q6#K85VJK3OT?\`6_IN;QDI;%:BE961BK*5
M93@@C!!I*Y1A1110`4444`%%%%`!1110`4444`:-EJTMLLL;8VS1"!IE13*B
MC=MVE@0=I=B`P(Y(Q@FKOVNR@T>*ZNM1C>?.)C#:R(B=]S#+^6@'5V;:#U(%
M8-.CDDA</&[(XZ,IP142IJ6_]?U]WE<=SI)8I(9"DJ,C#L13*IVVK&XU&&;4
M[FZ,2IL>.(KLEZ[2P(.-NX\IM)P`VX``7[8?V@UT;.WN=D#=957YTYPZE21S
M@_*<.O&Y1D9YI49+;7^OZ_6P[C**4@J2"""."#160SY$HHHK]=.`*TM#_P"0
MA+_UYW7_`*(DK-K2T/\`Y"$O_7G=?^B)*J'Q(F7PLS:***DH****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`J]IVL7^E>:MI/MBFQYT$B+)%+C.W?&P*OC)(W`X/(YJC1
M4RC&:Y9*Z`]YT'XHZ5XNU6"#6A;:/<20E)99"%@W*N1(K\$$G*E'R-H!5PP(
M?I9[=(Y[J*"XBG-J^R<(</$22%WH<,H;&02,,"""00:^8:Z_PC\1]<\)1R6<
M4TEUI4R>7)923.H52228F4@Q/RWS#N<X)`Q\YC<B3]_#/Y?\%O\`/U;-HU>Y
M[116=H/B_0O%&BP_9_M(UN-]D]L(XP[IM+>8J!AY@4+AO*7<2"1&-P4;=_IU
MUILWE7410G.T]F'M7SE6E.C+DJ*S-DT]45:***S`****`"BBB@`HHHH`****
M`"I$F>..6,$&*52DL;J&212""&4\$8)X/K4=%#5]QFL-5BBTB*VM;)'N8VYD
MO+^;YE/))D*RN3G@`C`'?@"BLFBH=.#U:O\`?_F%V?-%%%%?IYQ!6EH?_(0E
M_P"O.Z_]$25FUI:'_P`A"7_KSNO_`$1)50^)$R^%F;1114E!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`5Z-X3^*UUI=Y;?\)%;2ZQ;QY0S-<.)]A;.'
MYVS*NZ0JL@.&;AEKSFBL,1AJ6(CRU5=#4FMCZ;TRXT[Q%:ZCJ.DWEE]BM,R[
MOM0.V++X+APCQL`A)#+MQ@AVYPV2.2%RDB,CCJK#!%?..F:G>Z/J4&HZ=</;
MW<#;XY4Z@_R((R"#P02#Q7J/AWXMQ/I%OHFJ:=I5BD&XI>0VK*A&,E"D?^K9
MVR3(JL`2/W9&<?+8S(ZM*\J/O+\?^#^O9&\:J>YW=%6[J+3_`#X%TW5+:^2Z
M4O;"-P3,`6#;".)"NT[@I)7@D`$$U*\35.S-`HHHI`%%%%`!1110`4444`%%
M%%`'S11117Z8<85I:'_R$)?^O.Z_]$25FUI:'_R$)?\`KSNO_1$E5#XD3+X6
M9M%%%24%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`;OA;Q
MAK7@[4&O-&N_*,FT31.H:.90<X93^(R,$`G!&37KOAOXCZ#XBANFUV^DM=6=
M/,1)$CCC9P')1),JFS`3:)-K`G!D?.5\%HKS\9EM#%:R5I=U_7_!\RXS<3Z@
MDL9TMENU@N/LCD[));=XB0#CE'`9>?4<]LCFJU>+:%\2/$>BV\-D=0NKBPB=
M62$SLK1[0`-C#L`,!&#1\\HU>RZ3XH\-^-=4AMM"#VT\Z$F*>5$9'&\D%&(R
M"%!!C,F,G<%P"?E,9EE?"ZM7CW7Z_P!>2N;QFI$E%3W=E<V,GEW,+1M[C@_0
M]#4%><G?8L****!!1110`4444`?-%%%%?IAQA6EH?_(0E_Z\[K_T1)6;6EH?
M_(0E_P"O.Z_]$254/B1,OA9FT445)04444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%203RVT\<\$KQ31,'CDC8JR,#D$$<@@]ZCHH:
MOHP/2O!WQ6.C6M]9:U8)>I=?,+I4!>.0*P#M&"HE8DC<^Y7/\3-A<>I64MAK
M6A6FL:=>6CQW$YMFBBE=UCE+$*I9T0KD8QO"\LH!)9<_,=6]/U.]TN=IK*X>
M%W79(!RLB$@E'4\.IP,JP(/<&O$QN24J_OTO=E^']?U:[N:1J-;GT=)')"Y2
M1&1QU5A@BFURGAKXL6GB'4K"U\6S/:R;!;R72Q1^3(?GQ(Q`5HGR4!.63[V5
M7J.T%IYRSR6D@N(H<,S+C)C;E)1@D-&X!*L"1P0<%6`^6Q.%JX:7+55OU_K]
M;;FZDI;%:BBBN<84444`?-%%%%?IAQA6EH?_`"$)?^O.Z_\`1$E9M:6A_P#(
M0E_Z\[K_`-$254/B1,OA9FT445)04444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`5T/AGQKKGA-Y1IMY)]EF1TEM&D<1
M/N`!;"LI5N!AE(88'..*YZBHJ4X5(\LU=#3L>_:!X^T#Q)IT5G#:74&LHX'E
M7%U&7G5G8*L;N4$KC,8PY5R"3N<J=W3ZCI%YI;#[1&-C<+(IRI_S_2OEJNU\
M(?$>^\,WD4EW9Q:M#&GE*+AV65(MA41+)S^[Y!\M@R@J"`K?-7S>,R&UYX9_
M+_@M_P!=;LUC5[GL5%/\.WNF>-GNY='U"P5@?,CMC(4F"G!(>)A\NS<J[E9U
M8YQM^Z"OG)PG!\LHM/T9M='S+1117Z4<85I:'_R$)?\`KSNO_1$E%%5#XD3+
MX69M%%%24%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
8%`!1110`4444`%%%%`!1110`4444`?_9
`

#End
