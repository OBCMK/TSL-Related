#Version 7
#BeginDescription
Version 1.2   09.05.2006   th@hsbCAD.de
   - Bezugspunkt auf  projizierten Pfettenmittelpunkt geändert
Version 1.1   01.08.2005   th@hsbCAD.de
   - festen Basispunkt am Elementursprung definiert
   - Eigenschaften Farbe und Bemassungstil entfernt
   - Zuordnung zur gewählten Zone
Version 1.0   01.08.2005   th@hsbCAD.de
   - erzeugt eine Sägelinie, Fräslinie oder Sperrfläche in der gewählten Zone



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = {T("No"), T("Yes")};

	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZn(0,nArZn,T("Zone"),5);

	PropDouble dDepth(0, 0, T("Depth"));
	String sArTool[] = {T("Saw"), T("Mill"), T("NoNail")};
	PropString sTool(0,sArTool,T("Tool"));
	PropInt nTI1(1,0,T("Tooling index"));

	String sArSide[]= {T("Left"),T("Right")};
	int nArSide[]={_kLeft, _kRight};
	PropString sSide(1,sArSide,T("Side"));
	int nSide = nArSide[sArSide.find(sSide,0)];

	String sArTurn[]= {T("Against course"),T("With course")};
	int nArTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
	PropString sTurn(2,sArTurn,T("Turning direction"));
	int nTurn = nArTurn[sArTurn.find(sTurn,1)];

	int nArOShoot[]={_kNoOverShoot, _kOverShoot};
	PropString sOShoot(3,sArNY ,T("Overshoot"),0);
	int nOShoot = nArOShoot[sArNY.find(sOShoot,0)];

	int nArVacuum[]={_kNo, _kYes};
	PropString sVacuum(4,sArNY,T("Vacuum"),1);
	int nVacuum = nArVacuum[sArNY.find(sVacuum,1)];
			

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Pt0 = _Element[0].ptOrg();
		_PtG.append(getPoint(T("Select insertion point")));
		_PtG.append(getPoint(T("Select next point")));
		 Point3d ptLast = _PtG[1];
		while (1) 
		{
			PrPoint ssP2("\n" + T("Select next point") + " " + T("(optional)"),ptLast); 
	   	if (ssP2.go()==_kOk) 
			{
	      	ptLast = ssP2.value(); // retrieve the selected point
	      	_PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
	   	}
			else
      		break;
  		}// do while
		showDialog();
		return;
	}



// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	//_Pt0 = ptOrg;
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
// reposition grips to zone
	for (int i = 0; i < _PtG.length(); i++)
		_PtG[i] = _PtG[i] - vz * vz.dotProduct(_PtG[i] - el.zone(nZn).ptOrg());


//find tool
	int nTool = sArTool.find(sTool,0);
	
// create pline
	PLine pl;
	pl.setNormal(vz);
	if (nZn < 0)
		pl.setNormal(-vz);
		
	for (int i = 0; i < _PtG.length(); i++)
		pl.addVertex(_PtG[i]);
	if (nTool == 2)
		pl.close();
	pl.vis(nTool);	

// create tool
	double dMyDepth;
	if (dDepth == 0)
		dMyDepth = el.zone(nZn).dH();
	else
		dMyDepth = dDepth;
	if (nTool == 0)
		el.addTool(ElemSaw(nZn, pl, dMyDepth , nTI1, nSide, nTurn, nOShoot));
	else if (nTool == 1)
		el.addTool(ElemMill(nZn, pl, dMyDepth , nTI1, nSide, nTurn, nOShoot));	
	else if (nTool == 2)
		el.addTool(ElemNoNail(nZn, pl));
		
// assigning
	assignToElementGroup(el, TRUE, nZn, 'E');


#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`1M-&O!<9]!R?TH"Y)0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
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
@*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`_]D6
`



#End
