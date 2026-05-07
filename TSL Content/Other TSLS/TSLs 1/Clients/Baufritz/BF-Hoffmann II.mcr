#Version 7
#BeginDescription
Version 1.10   08.11. 2006   th@hsbCAD.de
   - Gehrungen und Sparrenverbindungen verbessert
Version 1.10   13.10. 2006   th@hsbCAD.de
   - Ausführung mit Gehrung korrigiert
Version 1.9   06.09. 2006   th@hsbCAD.de
   - 'Abstand aus Mitte' korrigiert
Version 1.8   22.08. 2006   th@hsbCAD.de
   - Ausrichtung Schwalbenschwanz bei geneigten Verbindungen korrigiert
Version 1.7   08.08.2006   Baufritz MN
    - Grundeinstellung von 2 Schwalben auf 1 Schwalbe geändert
Version 1.6   31.07. 2006   th@hsbCAD.de
    - Mehrfachauswahl möglich
Version 1.5   28.04. 2006   th@hsbCAD.de
   - Konus Vorgabewert = 0°
Version 1.4   24.04. 2006   th@hsbCAD.de
   - erzeugt Bohrung DM 50mm an Elementstoß-
     verbindungen
Version 1.3   05.04. 2006   th@hsbCAD.de
   - Tiefenkorrektur ergänzt
Version 1.2   27.03. 2006   th@hsbCAD.de
   - neue Eigenschaft 'Bearbeitung in Nebenträger  <ja>/nein'
Version 1.1   13.03. 2006   aj@hsb-cad.com
   - erzeugt einen einfachen oder mehrfach Hoffmannverbinder in
     beliebigen Ausrichtungen
   - der Verbinder wird immer relativ zum aktuellen BKS eingefügt







#End
#Type O
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 11
#KeyWords 
#BeginContents
//v: 1.0 original version. Date: 31/01/2006 author: Santiago Ramirez & Alberto Jena
//v: 1.11 add multiple dovetail Date: 13/03/2006 author: Alberto Jena
//v: 1.2 new property to toggle tooling in beam 0 on or of: 27/03/2006 author: th

U(1,"mm");
String sArNY[] = {T("No"),T("Yes")};

String strNoYes[] = {T("Yes"), T("No")};
PropString prMitre (0, strNoYes, T("Mitre connection"), 0);

PropString prToolIn0 (1, sArNY, T("Add tool to first beam"), 0);
int nToolIn0 = sArNY.find(prToolIn0);
PropDouble dDoveW(0, U(8),T("Dovetail Width"));
PropDouble dDoveD(1, U(14),T("Dovetail Depth"));
PropDouble dDoveA(2, U(0),T("Dovetail Angle"));

PropDouble dOffBottom(3, U(20),T("Offset from Bottom"));
PropDouble dXOff(4, U(0),T("Offset from Center"));
PropDouble dOffsetBetween(5, U(25), T("Offset Between"));

PropInt iQuantity (0, 1, T("Quantity of Doves"));

////////////////////////////////////////
// insert routine
if (_bOnInsert)
{
	showDialogOnce();
	
	if (prMitre == T("Yes"))// mitre connection
	{
		_Beam.append(getBeam(T("Select first beam")));
		_Beam.append(getBeam(T("Select second beam")));
	}
	else
	{
		// set TSL Props
		TslInst tsl;
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Beam lstBeams[2];
		Element lstElements[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];

		lstPropString.append(prMitre);
		lstPropString.append(prToolIn0);
		
		lstPropDouble.append(dDoveW);
		lstPropDouble.append(dDoveD);
		lstPropDouble.append(dDoveA);
		lstPropDouble.append(dOffBottom);
		lstPropDouble.append(dXOff);
		lstPropDouble.append(dOffsetBetween);
												
		
		// select male beams
		PrEntity ssE(T("Select male beam(s)"), Beam());
		Beam ssBeams[0];
  		if (ssE.go()) {
			ssBeams= ssE.beamSet();
  			reportMessage ("\n" + T("Number of beams selected") + ": " + ssBeams.length());
  		}

		//select female beam
		Beam bmFemale = getBeam(T("Select female beam"));	
		lstBeams[1] = bmFemale;
	
		// loop all male beams
		for (int i = 0; i < ssBeams.length(); i++)
		{
			// longitudinal connection
			int bIsLong = false;
			if(bmFemale.vecX().isParallelTo(ssBeams[i].vecX()))
			{
				_Pt0 = getPoint();
				lstPoints.append(_Pt0);
				bIsLong = TRUE;
			}
			
			lstBeams[0] = ssBeams[i];
			tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString ); // create new instance	
			
			// break further execution for longitudinal connection
			if (bIsLong)
				break;
		}	// next i
		
		eraseInstance();	
	}// endif not mitre
	return;
}

if (_Beam.length() < 2)
{
	eraseInstance();
	return;
}

// declare beams
	Beam bm0, bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];

// declare vectors
Vector3d vecFy;
Vector3d vx0, vx1;
Vector3d vxM, vyM, vzM;

//Origen point for the dove
Point3d ptOrg;

if(bm0.vecX().isParallelTo(bm1.vecX()))
	{
	// when the two beams are paralel
	//Definition of the plane for the beam streach Beam[0]
	_Pt0 = Line(bm0.ptCen(),bm0.vecX()).closestPointTo(_Pt0);
	vx0= _Pt0-bm0.ptCen();
	vx0.normalize();

	vx1= _Pt0-bm1.ptCen();
	vx1.normalize();
	if (vx0.dotProduct(vx1)>0)
		{
		if (vx0.length()>vx1.length())
			vx1=-vx1;
		else
			vx0=-vx0;
		}
	//Locate the origen of the dovetail
	ptOrg = _Pt0 + bm0.vecD(_ZE)*(bm0.dD(_ZE)*0.5);
	
	vzM = ptOrg-_Pt0;
	vzM.normalize();
	vyM = vx0.crossProduct(vzM);

	//Move the origen the offset that is required
	ptOrg = ptOrg + vyM*dXOff;
	ptOrg.vis(1);
	//Made the cuts
	bm0.addTool (Cut(_Pt0,vx0) ,1);
	bm1.addTool (Cut(_Pt0,vx1) ,1);

	}
else
	{
// find intersection point	
	Line ln(bm0.ptCen(), bm0.vecX());
	Plane pl(bm1.ptCen(), bm1.vecD(bm0.vecX()));
	_Pt0 = ln.intersect(pl,0);
	_Pt0.vis(2);

// declare vectors
	vx0 = _Pt0 - bm0.ptCen();
	vx0.normalize();
	vx0.vis(_Pt0, 0);	
	bm0.ptCen().vis(0);
	

	vx1 = bm1.vecX();
	vx1.normalize();
		
	bm1.ptCen().vis(2);

// declare mitre vector
	vxM = vx0+vx1;
	vxM.normalize();
	vxM.vis(_Pt0, 1);		
	
	vzM = vxM.crossProduct(vx0);

		
	
	vyM = vzM.crossProduct(vxM);

		
	
	
	vecFy = bm1.vecD(vx0);
	vecFy.vis(_Pt0,5);

	//Reposition of the Z vector, always point _ZE direction
	vzM=bm0.vecD(_ZE);	
	
	// The beams arenot paralel
	if (strNoYes.find(prMitre))
		{
		//NO
		double dFw = bm1.dD(vx0);
		_Pt0 = Line(_Pt0, vx0).intersect(Plane(bm1.ptCen(), bm1.vecD(vx0)),-0.5 * dFw);
		//_Pt0=_Pt0-vx0*((dFw*0.5)/cos(acos(vx0.dotProduct(vecFy))));
		bm0.addTool (Cut(_Pt0,vecFy) ,1);
		ptOrg = Line(_Pt0 + bm0.vecD(vzM) * 0.5 * bm0.dD(vzM), vx0).intersect(Plane(bm1.ptCen(), bm1.vecD(vx0)),-0.5 * bm1.dD(vx0)) +vx1*dXOff;
		
		}
	else
		{
		//YES
		// add cuts
		bm0.addTool(Cut(_Pt0, vyM),1);	
		bm1.addTool(Cut(_Pt0, -vyM),1);	
		ptOrg = _Pt0 + bm0.vecD(vzM) * 0.5 * bm0.dD(vzM) + vxM * dXOff;
		}
	//Locate ptOrg that it's use to made the dovetail
	vx1.vis(_Pt0, 2);
	vyM.vis(_Pt0, 3);
	vzM.vis(_Pt0, 150);	
//	ptOrg = _Pt0 + vzM*(bm0.dD(vzM)*0.5)+vx1*dXOff;
	//
	ptOrg.vis(2);
	}
	
//basics and props to made the dovetail
	double dAlfa = dDoveA;
	if (dAlfa<0 || dAlfa>30)
	{
		reportMessage("\n The angle is not valid");
		dAlfa=3;
		dDoveA.set(3);
	}

//Offset from the Bottom of the dovetail
	double dYHeight;
	if (bm0.dD(vzM)>bm1.dD(vzM))
		dYHeight = bm1.dD(vzM) - dOffBottom;
	else
		dYHeight = bm0.dD(vzM) - dOffBottom;

		
//Locate the number of doves always in the midle
	int nNumber=iQuantity;
	double dRelocation=0;
	if ((nNumber%2)==0)
	{
	//Pair
		dRelocation=(dOffsetBetween/2)*(nNumber-1);
	}
	else
	{
	//Odd
		dRelocation=(dOffsetBetween/2)*nNumber-(dOffsetBetween/2);
	}


// create dove
	for (int i=0; i<nNumber; i++)
	{
		if(bm0.vecX().isParallelTo(bm1.vecX()))
		{
			//vyM
			Dove dv0 (ptOrg+(vyM*i*dOffsetBetween)-(vyM*dRelocation), vx0, vzM, -vx0, dDoveW, dYHeight, dDoveD, dAlfa, _kFemaleEnd);	
			dv0.setDepthCorrection(FALSE);
			if(nToolIn0) bm0.addTool(dv0);
			Dove dv1 (ptOrg+(vyM*i*dOffsetBetween)-(vyM*dRelocation), -vx1, vzM, -vx1, dDoveW, dYHeight, dDoveD, dAlfa, _kFemaleEnd);
			dv1.setDepthCorrection(FALSE);
			bm1.addTool(dv1);
		}
		else
		{
			if (strNoYes.find(prMitre))
			{

				vzM = bm0.vecD(vzM);
				vx1.vis(_Pt0, 2);
					vecFy.vis(_Pt0, 2);
					vzM.vis(_Pt0, 2);				
								
				//NO
				Dove dv0 (ptOrg+(vx1*i*dOffsetBetween)-(vx1*dRelocation), vx1, vzM, -vecFy, dDoveW, dYHeight, dDoveD, dAlfa, _kFemaleEnd);	
				dv0.setDepthCorrection(FALSE);
				if(nToolIn0) bm0.addTool(dv0);
				Dove dv1 (ptOrg+(vx1*i*dOffsetBetween)-(vx1*dRelocation), vx1, vzM, vecFy, dDoveW, dYHeight, dDoveD, dAlfa, _kFemaleSide);	
				dv1.setDepthCorrection(FALSE);
				bm1.addTool(dv1);
			}
			else
			{
				//YES
				Dove dv0 (ptOrg+(vxM*i*dOffsetBetween)-(vxM*dRelocation), vyM, vzM, -vyM, dDoveW, dYHeight, dDoveD, dAlfa, _kFemaleEnd);	
				dv0.setDepthCorrection(FALSE);
				if(nToolIn0) bm0.addTool(dv0);
				Dove dv1 (ptOrg+(vxM*i*dOffsetBetween)-(vxM*dRelocation), -vyM, vzM, vyM, dDoveW, dYHeight, dDoveD, dAlfa, _kFemaleEnd);	
				dv1.setDepthCorrection(FALSE);
				bm1.addTool(dv1);
			}
		}
	}


int color=bm0.color();
//Display dp(color);
Display dp(4);

for (int i=0; i<nNumber; i++)
{
	PLine pl;
	if(bm0.vecX().isParallelTo(bm1.vecX()))
	{
		pl.addVertex(ptOrg+(vyM*i*dOffsetBetween)-(vyM*dRelocation) -  vyM* dDoveW+ vx0* dDoveD);
		pl.addVertex(ptOrg+(vyM*i*dOffsetBetween)-(vyM*dRelocation) + vyM* dDoveW+ vx0* dDoveD);	
		pl.addVertex(ptOrg+(vyM*i*dOffsetBetween)-(vyM*dRelocation) + 0.7 * vyM* dDoveW);		
		pl.addVertex(ptOrg+(vyM*i*dOffsetBetween)-(vyM*dRelocation) + vyM* dDoveW- vx0* dDoveD);	
		pl.addVertex(ptOrg+(vyM*i*dOffsetBetween)-(vyM*dRelocation) -  vyM* dDoveW- vx0* dDoveD);
		pl.addVertex(ptOrg+(vyM*i*dOffsetBetween)-(vyM*dRelocation) -  0.7 * vyM* dDoveW);
	}
	else
	{
		if (strNoYes.find(prMitre))
		{
			pl.addVertex(ptOrg+(vx1*i*dOffsetBetween)-(vx1*dRelocation) - vx1  * dDoveW + vecFy * dDoveD);
			pl.addVertex(ptOrg+(vx1*i*dOffsetBetween)-(vx1*dRelocation) + vx1 * dDoveW + vecFy * dDoveD);	
			pl.addVertex(ptOrg+(vx1*i*dOffsetBetween)-(vx1*dRelocation) + 0.7 * vx1 * dDoveW);	
			pl.addVertex(ptOrg+(vx1*i*dOffsetBetween)-(vx1*dRelocation) + vx1 * dDoveW - vecFy * dDoveD);	
			pl.addVertex(ptOrg+(vx1*i*dOffsetBetween)-(vx1*dRelocation) - vx1 * dDoveW - vecFy * dDoveD);
			pl.addVertex(ptOrg+(vx1*i*dOffsetBetween)-(vx1*dRelocation) - 0.7 * vx1 * dDoveW);
		}
		else
		{
			vyM.normalize();
			pl.addVertex(ptOrg+(vxM*i*dOffsetBetween)-(vxM*dRelocation) - vxM * dDoveW + vyM * dDoveD); //* 2
			pl.addVertex(ptOrg+(vxM*i*dOffsetBetween)-(vxM*dRelocation) + vxM * dDoveW + vyM * dDoveD); //  * 2	
			pl.addVertex(ptOrg+(vxM*i*dOffsetBetween)-(vxM*dRelocation) + .7 * vxM * dDoveW );		
			pl.addVertex(ptOrg+(vxM*i*dOffsetBetween)-(vxM*dRelocation) + vxM * dDoveW - vyM * dDoveD);// * 2	
			pl.addVertex(ptOrg+(vxM*i*dOffsetBetween)-(vxM*dRelocation) - vxM * dDoveW - vyM * dDoveD);// * 2
			pl.addVertex(ptOrg+(vxM*i*dOffsetBetween)-(vxM*dRelocation) - 0.7 * vxM * dDoveW );
		}
	}
	pl.close();
	dp.draw(pl);
}

// check elements
	Element el0,el1;
	el0 = _Beam[0].element();
	el1 = _Beam[1].element();

// add weinmann drills if elements are different
	if (el0 != el1){
		Vector3d vyDr = _Beam[0].vecD(_X1);
		assignToElementGroup(el0, TRUE, 0, 'E');
		Vector3d vzEl = el0.vecZ();
		Point3d ptDr = _Pt0 - vzEl * (vzEl.dotProduct(_Pt0 - el0.zone(1).ptOrg()) - el0.zone(1).dH());
		ElemDrill elDr(1, ptDr, -vzEl,el0.zone(1).dH() + U(2), U(50),1 );
		el0.addTool(elDr);			
		ptDr.vis(3);
	}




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
M"`$B`6D#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"G0`4`%`!0`4`%`!0`4`%`
M!0`J??7ZTGL-;FM68!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0!5O_`+B?6JCN'0I58@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`%3[Z_6D]AK<UJS`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`*M_P#<3ZU4=PZ%*K$%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`J??7ZTGL-;FM68!0`4`%`!0`4`%`!0`4`%`!0`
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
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
C`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``_]D!
`






#End
