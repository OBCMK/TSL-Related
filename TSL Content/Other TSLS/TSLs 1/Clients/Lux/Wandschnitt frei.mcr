#Version 7
#BeginDescription
erzeugt einen freien Schnitt am Wandende
Version 1.2   20.08.2004   th@hsb-systems.de
   - neue Option 'Gehrung schneiden'  Ja/<Nein>
   - Visualisierung des Gehrungsschnittes in der Planansicht
   - Visualisierung bei nicht berechneten Wänden erweitert
Version 1.1   17.05.2004   th@hsb-systems.de
   Bemassung in Elementansicht ergänzt
Version 1.0   17.05.2004   th@hsb-systems.de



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
U(1,"mm");

String sArNY[] = {T("No"),T("Yes")};
PropString sWithMitreCut(5, sArNY, T("cut mitre"),0);

if (_bOnInsert){
	_Element.append(getElement("\n" + T("select Element")));
	_Pt0 = getPoint("\n" + T("pick first point"));
	_PtG.append(getPoint("\n" + T("pick second point")));
}


Element el = _Element[0];

Vector3d vx, vy, vz;
vx = el.coordSys().vecX();
vy = el.coordSys().vecY();
vz = el.coordSys().vecZ();
Point3d p0 = el.coordSys().ptOrg();

Vector3d vxCut, vyCut, vzCut;
vyCut =   _Pt0 - _PtG[0];
vyCut.normalize();
vzCut = vy;
vxCut = vyCut.crossProduct(vzCut);


//find outline polyline points
PLine plOL = el.plOutlineWall();
Point3d pOL[] = plOL.vertexPoints(TRUE);
Point3d pMid;
pMid.setToAverage(pOL);

//check if cutis left orright
int bIsLeft = 1;
if (vx.dotProduct(_Pt0 - pMid) > 0) bIsLeft = -1;

// erase invalid tool
if (vx.dotProduct(vxCut)==0){
	reportNotice("\n" +  T("Cutting along the element axis not possible. Tool will be deleted."));
	eraseInstance();
}


assignToElementGroup(el,TRUE,0,'E');

//inverse direction if necess.
//check Dir
if (bIsLeft == -1 && vx.dotProduct(vxCut) < 0 ||
	 bIsLeft == 1 && vx.dotProduct(vxCut) > 0)
		vxCut = -vxCut;

vxCut.vis(_PtG[0], 1);
vyCut.vis(_PtG[0], 3);
vzCut.vis(_PtG[0], 150);

Cut ct0(_Pt0, vxCut);
ct0.excludeMachineForCNC(_kAnyMachine);

Beam bm[0];
bm = el.beam();
Sheet sh[0];
sh = el.sheet();

if (sWithMitreCut == sArNY[1]){
	for (int i = 0; i < bm.length(); i++) bm[i].addTool(ct0,0);
	for (int i = 0; i < sh.length(); i++) sh[i].addTool(ct0,0);
}

//now do vis for plan view
	// get grips for arrow
	if (_PtG.length() < 2) _PtG.append(_Pt0 - vxCut * U(50));
	if (_PtG.length() < 3) _PtG.append(_Pt0 - vxCut * U(271));

	//get vectors depending on arrowgrips
	Vector3d vxPf = _PtG[1] - _PtG[2];
	vxPf.normalize();
	vxPf.vis(_PtG[1], 3);

	//draw arrow
	PLine plAPfeil(vy);
	plAPfeil.addVertex(_PtG[1]);
	plAPfeil.addVertex(_PtG[1] - vxPf * U(91) - vxPf.crossProduct(vy) * U(19.5));
	plAPfeil.addVertex(_PtG[1] - vxPf * U(91) - vxPf.crossProduct(vy) * U(1.3));
	plAPfeil.addVertex(_PtG[1] - vxPf * U(221) - vxPf.crossProduct(vy) * U(1.3));
	plAPfeil.addVertex(_PtG[1] - vxPf * U(221) + vxPf.crossProduct(vy) * U(1.3));
	plAPfeil.addVertex(_PtG[1] - vxPf * U(91) + vxPf.crossProduct(vy) * U(1.3));
	plAPfeil.addVertex(_PtG[1] - vxPf * U(91) + vxPf.crossProduct(vy) * U(19.5));
	plAPfeil.close();
	Display dpPlan(0);
	dpPlan.elemZone(el,0, 'Z');
	//dpPlan.addViewDirection(vy);
	dpPlan.draw(plAPfeil);


//define dimlines
	Display dpElement(92);
	dpElement.addViewDirection(vz);
	dpElement.elemZone(el,0, 'D');
	if (_PtG.length() < 4) _PtG.append(_Pt0 - vy * U(300));
	DimLine dl;
	Dim dim;
	dl=DimLine(_PtG[3],vx,vy);
	// get dim points on plOutline
		Point3d pDimCut[0];
		pDimCut = plOL.intersectPoints(_Pt0, vyCut);

	// draw dim and cutting line if dim points found
		if (pDimCut.length() > 1){
			dim=Dim(dl,pDimCut[0] ,pDimCut[1]);
			dpElement.dimStyle("HSB25");	
			dpElement.draw(dim);

		// draw cutting line at mitre in planview
			Display dpMitre(170);
			dpMitre.elemZone(el, 0, 'C');
			PLine plMitreCut(_ZW);
			plMitreCut.addVertex(pDimCut[0] - vxCut * U(3) - vyCut * U(100));
			plMitreCut.addVertex(pDimCut[0] + vxCut * U(3) - vyCut * U(100));
			plMitreCut.addVertex(pDimCut[1] + vxCut * U(3) + vyCut * U(100));
			plMitreCut.addVertex(pDimCut[1] - vxCut * U(3) + vyCut * U(100));
			plMitreCut.close();
			PlaneProfile ppMitreCut(plMitreCut);
			dpMitre.draw(ppMitreCut, _kDrawFilled);
		}// end if pDimCut.length()

	


#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`,0`>``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$`#0C)RTG(#0M*BTZ-S0]3H)43D='3I]R>%Z"O:;&P[FF
MMK/0ZO_^T-W_X+.V____________ROO___________\!-SHZ3D1.F514F?_7
MMM?_________________________________________________________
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
M`P$``A$#$0`_`-2@`H`*`"@`H`*`"@"K??<C_P!__P!E-1/X0,^X^_\`A40V
M+B14R@H`*`"@`H`*`"@`H`*`"@!\7W_PI2)):@H*`"@!DP^2JCN3(KUH(*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#HJLD*`"@`H`*`"@`
MH`JWWW(_]_\`]E-1/X0,^X^_^%1#8N)%3*"@`H`*`"@`H`*`"@`H`*`')]\4
M/8DFK,H*`"@!LO\`JC36Y,BM6H@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`.BJR0H`*`"@`H`*`"@"K??<C_W_`/V4U$_A`S[C[_X5$-BX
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
A`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`__9
`#End




#End
