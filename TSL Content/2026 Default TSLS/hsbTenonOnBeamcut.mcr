#Version 8
#BeginDescription
version  value="1.10" date="28may13" author="th@hsbCAD.de"
minor bugfix

missing beams do not rise error message, but delete the tool
contact face detection enhanced

new options to align the tenon with the male beam










#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 10
#KeyWords 
#BeginContents
/// <insert>
/// This tsl creates a tenon as t-connection. it uses the real body of the female beam for it's location
/// </insert>

/// History
///<version  value="1.9" date="28may13" author="th@hsbCAD.de"> minor bugfix</version>
///<version  value="1.8" date="26mar13" author="th@hsbCAD.de"> missing beams do not rise error message, but delete the tool</version>
///<version  value="1.7" date="20feb13" author="th@hsbCAD.de"> contact face detection enhanced</version>
///<version  value="1.6" date="20feb13" author="th@hsbCAD.de"> new options to align the tenon with the male beam</version>
/// Version 1.5   19.02.2010   th@hsbCAD.de
/// DE   Einfügeverhalten verbessert
/// neue Eigenschaften um die Absätze zu beeinflussen
/// EN   Insert mechanism enhanced
/// new properties to control the gap in length of the tenon
/// Version 1.4   24.07.2008   th@hsbCAD.de
/// DE   Zapfenloch verbessert
/// EN   Female Mortise enhanced
/// Version 1.3   14.07.2008   aj@hsb-cad.com
/// EN   Add Gap on Length Property
/// DE   Rückschnitt Zapfenlänge ergänzt
/// 
/// Version 1.2   02.06.2008   th@hsbCAD.de
/// EN   stretching on special tool intersections enhanced
/// DE   Streckverhalten bei Bearbeitungsüberschneidungen verbessert
/// 
/// Version 1.1   24.02.2008   th@hsbCAD.de
/// EN   bugFix complex contours
/// DE   bugFix bei aufwendigeren Stab-Formen
/// 
/// Version 1.0   08.01.2008   th@hsbCAD.de
/// EN   creates a tenon connection between two beams.
///    The plane to stretch is taken from the solid at the intersection. Useful on half logs
/// DE   erzeugt eine Zapfenverbindung zwischen zwei Stäben.
///    Die Streckebene wird vom Volumenkörper des durchlaufenden Balken abgleitet
///    u.a. hilfreich bei Verbindungen an halben Bohlen

// basics and props
	U(1,"mm");
	double dEps = U(.1);
	String sArNY[] = { T("No"), T("Yes")};
	//PropInt nXX(0, 0, T("Int"));
	PropDouble dWidth(0, U(40), T("|Width|"));
	PropDouble dDepth(1, U(50), T("|Depth|"));
	PropDouble dOff1(2, 0, T("|Offset|") + " 1");
	PropDouble dOff2(3, 0, T("|Offset|") + " 2");
	PropDouble dToleranceLengthLeft(7, 0, T("|Tolerance length left|"));
	PropDouble dToleranceLengthRight(8, 0, T("|Tolerance length right|"));	
	
	PropDouble dOff3(5, 0, T("|Offset from axis|"));
	PropDouble dGap(4, 0, T("|Tolerance depth|"));
	PropDouble dGapLength(6, 0, T("|Gap on Length|"));
	//
	String sArAlign[] = {T("|Parallel female beam|"),T("|Perpendicular female beam|"),T("|Parallel with projected Z-axis of tenon beam|"),T("|Perpedicular to projected Z-axis of tenon beam|")};

	PropString sAlign(0, sArAlign, T("|Alignment|"));		
	int nArShape[]={_kNotRound,_kRound,_kRounded};
	String sArShape[] = {T("|Rectangular|"),T("|Round|"),T("|Rounded|")};
	PropString sShape(1, sArShape, T("|Shape|"));		

// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }

		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();		
		// set properties from catalog		
		else	
			setPropValuesFromCatalog(_kExecuteKey);	
			
		PrEntity ssE(T("|Select male beam(s)|"), Beam());
		Beam bm[0];
		if (ssE.go())
			bm= ssE.beamSet();


		PrEntity ssE2(T("|Select female beam(s)|"), Beam());
		Beam bmFemale[0];
		if (ssE2.go())
			bmFemale= ssE2.beamSet();
		
		// declare TSL Props
		TslInst tsl;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam lstBeams[2];			// T-connection will be always made with 2 beams
		Element lstElements[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];

		lstPropDouble.append(dWidth);
		lstPropDouble.append(dDepth);
		lstPropDouble.append(dOff1);
		lstPropDouble.append(dOff2);		
		lstPropDouble.append(dGap);		
		lstPropDouble.append(dOff3);
		lstPropDouble.append(dGapLength);
		lstPropDouble.append(dToleranceLengthLeft);
		lstPropDouble.append(dToleranceLengthRight);	
		
		lstPropString.append(sAlign);
		lstPropString.append(sShape);
						
		for (int i = 0; i < bm.length(); i++)
		{
			//T connection 			
			lstBeams[0] = bm[i];
			
			// filter females
			Beam bmFilter[0];
			bmFilter = bm[i].filterBeamsTConnection(bmFemale, U(500), true) ;
			for (int j = 0; j < bmFilter.length(); j++)
			{
				lstBeams[1] = bmFilter[j];		
				// create new instance	
				tsl.dbCreate(scriptName(), vUcsX,vUcsY,lstBeams, lstElements, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString ); 	
			}	
		}// next i
		
		eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________


// validation
	if (_Beam.length()<2)
	{
		reportMessage("\n" + T("|This tool requires at least two beams.|"));
		eraseInstance();
		return;	
	}	
	
// ints
	int nAlign = sArAlign.find(sAlign);
	int nShape = nArShape[sArShape.find(sShape)];
	setExecutionLoops(2);
	
// declare standards
	Beam bm0, bm1;
	bm0 = _Beam[0];
	bm0.vecZ().vis(_Pt0,40);
	bm1 = _Beam[1]; 
	Point3d ptOrg = _Pt0;
	Vector3d vx,vy,vz;
	vx=_Z1;
	vy=vx.crossProduct(_X1);
	
	if (vy.isParallelTo(_Y0) && !vy.isCodirectionalTo(_Y0))
		vy*=-1;	
	else if (vy.isParallelTo(_Z0) && !vy.isCodirectionalTo(_Z0))
		vy*=-1;
	
	vz=vx.crossProduct(-vy);
	
	if (nAlign == 1)
	{
		Vector3d vt = vz;
		vz = vy;	
		vy = -vt;
	}	
	else if (nAlign == 2)
	{
		Vector3d vt = vz;
		vz = bm0.vecD(vz);	
		vy = vx.crossProduct(-vz);
	}	
	else if (nAlign == 3)
	{
		Vector3d vt = vz;
		vz = -bm0.vecD(vy);	
		vy = vx.crossProduct(-vz);
	}	
	vz=vx.crossProduct(vy);		
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);


// get intersecting body
	Body bd0Envelope(bm0.ptCen(), bm0.vecX(), bm0.vecY(), bm0.vecZ(), bm0.solidLength(), bm0.solidWidth(), bm0.solidHeight(),0,0,0);
	//Body bd0Envelope(bm0.ptCen(), bm0.vecX(), bm0.vecY(), bm0.vecZ(), bm0.solidLength(), bm0.solidWidth()+dEps, bm0.solidHeight()+dEps,0,0,0);
	bd0Envelope.subPart(bm1.envelopeBody());
	Body bdInt = bd0Envelope;
	Body bd1Real = bm1.realBody();
	bdInt.transformBy(_X0*bm1.dD(_X0));
	bdInt.intersectWith(bd1Real);
	bdInt.vis(6);
	
// get section
	CoordSys csPP(ptOrg, vx,vy,vz);
	PlaneProfile ppReal(csPP);	
	ppReal = bdInt.shadowProfile(Plane(ptOrg,_X1));//shadowProfile	//getSlice
	//ppReal.vis(3);	
	
// get biggest ring
	PLine pl[] = ppReal.allRings();
	PLine plMax;
	double dMax;
	for (int i = 0; i < pl.length(); i++)
	{
		if (pl[i].area() > dMax)	
		{
			dMax = pl[i].area();
			plMax = pl[i];	
		}
	}
	ppReal = PlaneProfile(plMax);	
	ppReal.vis(5);	
	
// get ref point from intersection
	LineSeg ls = ppReal.extentInDir(vx);
	Plane pn(ls.ptMid()-vx * 0.5 * abs(vx.dotProduct(ls.ptStart()-ls.ptEnd())), vx);
	Point3d ptRef = Line(_Pt0,vx).intersect(pn,0);
	
// if no intersection area could be found set ref to upper intersection body
	if (ppReal.area() < pow(dEps,2))ptRef= bdInt.ptCen() - _X0 * bdInt.lengthInDirection(_X0);	
	ptRef.vis(2);	
	
	
// declare the display pp
	PlaneProfile ppTool;
	
// offset
	ptRef.transformBy(vz * 0.5 * (dOff1-dOff2) + vy * dOff3);		
	
// the distance between _Pt0 and the ref pppoint
	double dToolOffset = vx.dotProduct(ptRef-_Pt0);	
	
	double dLength =bm0.dD(vz)-dOff1-dOff2;	
	
// limit
	if (dLength > 0 && dWidth > 0 && dDepth > 0)
	{
	// stretch
		bm0.addTool(Cut(ptRef+vx*dDepth,vx),1);	
	// add mortise
		Mortise ms(ptRef-vx*(dGapLength), vy, vz,vx, dWidth, dLength,dDepth+dGapLength, 0,0,1);//AJ+dGapLength
		ms.setEndType(_kMaleEnd);
		ms.setRoundType(nShape);
		bm0.addTool(ms);	
	
	// add house
		Point3d ptMs = ptRef;
		ptMs.transformBy(vz*.5*(dToleranceLengthLeft-dToleranceLengthRight));
		ptMs.vis(4);
		Mortise msFemale(ptMs, vy, vz,vx, dWidth, dLength+dToleranceLengthLeft+dToleranceLengthRight,dDepth+dGap+dGapLength, 0,0,1);
		msFemale.setEndType(_kFemaleSide);
		msFemale.setRoundType(nShape);
		bm1.addTool(msFemale);	
	
	// display pp
		ppTool= bm0.realBody().getSlice(Plane(ptRef + vx * .5 * dDepth,vx));
		ppTool .transformBy(vx *.5 * dDepth);
	}
	else
	{
	// stretch
		bm0.addTool(Cut(_Pt0,vx),1);	
		ppTool= bm0.realBody().shadowProfile(Plane(_Pt0,vx));
	}

// display
	Display dp(3);
	dp.draw(ppTool );			
/*






	



	


	

	
	


*/







#End
#BeginThumbnail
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
@P``'$,`,+>JJ!"A@`3T,Z4E1FE*5KI2E+75I8@("`#L`
`










#End
