#Version 8
#BeginDescription
/// Version 1.5    12.02.2010   th@hsbCAD.de
/// Lattenhöhe (E) kann direkt angegeben werden. Ist die Lattenhöhe <=0, so wird diese aus der
/// Lage und (D) berechnet
/// Länge Latte korrigiert
/// Farbe Latte = 42
/// Zurdnung der Latte zur Zone 0 des Deckenelementes (wenn möglich)
#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Deckenbalkenverbindung gegen ein Stahlträger. Es kann
/// optional eine Schublatte erzeugt werden
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 1.5    12.02.2010   th@hsbCAD.de
/// Lattenhöhe (E) kann direkt angegeben werden. Ist die Lattenhöhe <=0, so wird diese aus der
/// Lage und (D) berechnet
/// Länge Latte korrigiert
/// Farbe Latte = 42
/// Zurdnung der Latte zur Zone 0 des Deckenelementes (wenn möglich)
/// Version 1.4    22.01.2010   th@hsbCAD.de
/// Plattenrückschnitt ergänzt
/// Version 1.3    22.10.2009   th@hsbCAD.de
/// Erzeugt optional eine Schublatte. Wird eine Schublatte erzeugt, so sind einige Eigenschaften 
/// von der direkten Bearbeitung gesperrt und statt dessen über die Eigenschaften und die Lage der Schublatte zu beeinflußen
/// Version 1.2    14.10.2009   th@hsbCAD.de
/// - neue Parameter
/// Version 1.1    14.08.2008   th@hsbCAD.de
/// Version 1.0    13.08.2008   th@hsbCAD.de
///    - abgeleitet von T-Anschluß Stahlträger 1.3
///    - Lattenausklinkung bei mindestens 3 Stäben
/// © 2003 Thorsten Huck hsb-Systems gmbh 18.06.03
 
// basics and props
	U(1,"mm");
	double dEps = U(.01);
	PropDouble dGapHorTop(1,U(0),"(A)  Abstand Flansch oben horizontal");
	dGapHorTop.setDescription("Abstand Flansch oben horizontal bzw. Lattenbreite");	
	PropDouble dRS(0,U(10),"(B)  Stegabstand");
	dRS.setDescription("Stegabstand");	
	PropDouble dGapHorBottom(3,U(5),"(C)  AbstandFlansch unten horizontal");
	dGapHorBottom.setDescription("Abstand Flansch unten horizontal");	
	PropDouble dTol(2,U(10),"(D)  Abstand Flansch oben vertikal");
	dTol.setDescription("Abstand Flansch oben vertikal, wird nur verwendet, wenn Lattenhöhe <= 0");	
	PropDouble dHeightLath(4,U(60),"(E)  Lattenhöhe");
	dHeightLath.setDescription("Lattenhöhe (0 = Berechnunng mit Abstand Flansch oben)");	
		
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	PropInt nColor (0,3,T("|Color|"));	
	
	setExecutionLoops(2);
	
	String sTyp[]={"HEA 100", "HEA 120", "HEA 140", "HEA 160", "HEA 180", "HEA 200", "HEA 220", "HEA 240", "HEA 260", "HEA 280", "HEA 300", "HEA 320", "HEA 340", "HEA 360", "HEA 400", "HEA 450", "HEA 500", "HEA 550", "HEA 600", "HEA 650", "HEA 700", "HEA 800", "HEA 900", "HEA 1000", "HLA 1000 A", "HXA 1000 A", "HEB 100", "HEB 120", "HEB 140", "HEB 160", "HEB 180", "HEB 200", "HEB 220", "HEB 240", "HEB 260", "HEB 280", "HEB 300", "HEB 320", "HEB 340",
		"HEB 360", "HEB 400", "HEB 450", "HEB 500", "HEB 550", "HEB 600", "HEB 650", "HEB 700", "HEB 800", "HEB 900", "HEB 1000", "HL 1000 B", "HX 1000 B", "HEM 100", "HEB 120", "HEM 140", "HEM 160", "HEM 180", "HEM 200", "HEM 220", "HEM 240", "HEM 260", "HEM 280", "HEM 300", "HEM 320", "HEB 340", "HEM 360", "HEM 400", "HEM 450", "HEM 500", "HEM 550", "HEM 600", "HEM 650", "HEM 700", "HEM 800", "HEM 900", "HEM 1000", "HL 1000 M", "HX 1000 M",
		"IPE 80", "IPE 100", "IPE 120", "IPE 140", "IPE 160", "IPE 180", "IPE 200", "IPE 220", "IPE 240", "IPE 270", "IPE 300", "IPE 330", "IPE 360", "IPE 400", "IPE 450", "IPE 500", "IPE 550", "IPE 600", "U 30-15", "U 30 ", "U 40-20", "U 40 ", "U 50-25", "U 50", "U 60", "U 65", "U 80", "U 100", "U 120", "U 140", "U 160", "U 180", "U 200", "U 220", "U 240", "U 260", "U 280", "U 300", "U 320", "U 350", "U 380", "U 400"};
	double dSteg[]={U(5), U(5), U(5.5), U(6), U(6), U(6.5), U(7), U(7.5), U(7.5), U(8), U(8.5), U(9), U(9.5), U(10), U(11), U(11.5), U(12), U(12.5), U(13), U(13.5), U(14.5), U(15), U(16), U(16.5), U(16.5), U(18), U(6), U(6.5), U(7), U(8), U(8.5), U(9), U(9.5), U(10), U(10), U(10.5), U(11), U(11.5), U(12),
		U(12,5), U(13.5), U(14), U(14.5), U(15), U(15.5), U(16), U(17), U(17.5), U(18.5), U(19), U(19), U(19), U(12), U(12.5), U(13), U(14), U(14.5), U(15), U(15.5), U(18), U(18), U(18.5), U(21), U(16), U(21), U(21), U(21), U(21), U(21), U(21), U(21), U(21), U(21), U(21), U(21), U(21), U(21), U(21),
		U(3,8), U(4.1), U(4.4), U(4.7), U(5), U(5.3), U(5.6), U(5.9), U(6.2), U(6.6), U(7.1), U(7.5), U(8), U(8.6), U(9.4), U(10.2), U(11.1), U(12), U(4), U(5), U(5), U(5), U(5), U(5), U(5), U(5.5), U(6), U(6), U(6), U(7), U(7), U(7.5), U(8), U(8.5), U(9), U(9.5), U(10), U(10), U(14), U(14), U(13.5), U(14)};
	double dGurt[]={U(8), U(8), U(8.5), U(9), U(9.5), U(10), U(11), U(12), U(12.5), U(13), U(14), U(15.5), U(16.5), U(17.5), U(19), U(21), U(23), U(24), U(25), U(26), U(27), U(28), U(30), U(31), U(31), U(32), U(10), U(11), U(12), U(13), U(14), U(15), U(16), U(17), U(17.5), U(18), U(19), U(20.5), U(21.5),
		U(22,5), U(24), U(26), U(28), U(29), U(30), U(31), U(32), U(33), U(35), U(36), U(36), U(36), U(20), U(21), U(22), U(23), U(24), U(25), U(26), U(32), U(32.5), U(33), U(39), U(29), U(40), U(40), U(40), U(40), U(40), U(40), U(40), U(40), U(40), U(40), U(40), U(40), U(40), U(40),
		U(5,2), U(5.7), U(6.3), U(6.9), U(7.4), U(8), U(8.5), U(9.2), U(9.8), U(10.2), U(10.7), U(11.5), U(12.7), U(13.5), U(14.6), U(16), U(17.2), U(19), U(4.5), U(7), U(5.5), U(7), U(6), U(7), U(6), U(7.5), U(8), U(8.5), U(9), U(10), U(10.5), U(11), U(11.5), U(12.5), U(13), U(14), U(15), U(16), U(17.5), U(16), U(16), U(18)};
	double dRund[]={U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(30), U(30), U(30), U(30), U(30), U(12), U(12), U(12), U(15), U(15), U(18), U(18), U(21), U(24), U(24), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(30), U(30), U(30), U(30), U(30),
		U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(30), U(30), U(30), U(30), U(30), U(12), U(12), U(12), U(15), U(15), U(18), U(18), U(21), U(24), U(24), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(30), U(30), U(30), U(30), U(30),
		U(5), U(7), U(7), U(7), U(9), U(9), U(12), U(12), U(15), U(15), U(15), U(18), U(18), U(21), U(21), U(21), U(24), U(24), U(2), U(3.5), U(2.5), U(3.5), U(3), U(3.5), U(3), U(4), U(4), U(4.5), U(4.5), U(5), U(5.5), U(5.5), U(6), U(6.5), U(6.5), U(7), U(7.5), U(8), U(8.75), U(8), U(8), U(9)};
	
	double dStD,dGuD,dRu;
	double dWinkH;

// on insert
	if (_bOnInsert)
	{
		String sArNY[] = {T("|No|"),T("|Yes|")};
		PropString sCreateLath(1,sArNY,T("|Create Lath|"));
		sCreateLath.setDescription("Option zum Ergzeugen einer Schublatte");	
		showDialog();
		int nCreateLath = sArNY.find(sCreateLath);
		
		
		Beam bm[0],bmMale[0], bmFemale;
		PrEntity ssB(T("|Select male beams|"), Beam());
		if (ssB.go())
			bm=ssB.beamSet();
		bmFemale = getBeam(T("|Select female beam|"));
		Vector3d vx = bmFemale.vecX();
		Vector3d vy = bmFemale.vecY();
		Vector3d vz = bmFemale.vecZ();
				
		// collect males and its intersecting points
		Point3d ptX[0];
		for (int i=0;i<bm.length();i++)
		{
			if (bm[i].vecX().isParallelTo(vx) && bmMale.find(bm[i])>-1) continue;
			
			Vector3d vxMale = bm[i].vecX();
			if (vxMale.dotProduct(bmFemale.ptCen()-bm[i].ptCen())<0)
				vxMale*=-1;
			ptX.append(Line(bm[i].ptCen()+.5*bm[i].vecD(_ZW)*bm[i].dD(_ZW), vxMale ).intersect(Plane(bmFemale.ptCen(),bmFemale.vecD(-vxMale)),.5*bmFemale.dD(vxMale)));	
			bmMale.append(bm[i]);
		}
		
		// order the male beams along the vx of the female
		for (int i=0;i<ptX.length();i++)	
			for (int j=0;j<ptX.length()-1;j++)
			{
				double d1, d2;
				d1 =vx.dotProduct(ptX[j]-bmFemale.ptCen()); 
				d2 =vx.dotProduct(ptX[j+1]-bmFemale.ptCen()); 
				if (d1>d2)
				{
					ptX.swap(j,j+1);
					bmMale.swap(j,j+1);
				}	
			}

		// declare the tslProps
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[2];
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];

		
		// create the lath
		if (nCreateLath && bmMale.length()>1)
		{
			// detect profile		
			String sProfName = bmFemale.name("profile");	sProfName.makeUpper();
			int nFound=-1;
			for (int i=0; i<sTyp.length(); i++) 
			{
				String sTypeName = sTyp[i];
				sTypeName.makeUpper();
				if (sTypeName== sProfName)
				{
					dStD=dSteg[i];
					dGuD=dGurt[i];
					dRu=dRund[i];
					nFound=1;
				}
			}
			

			// get lath dimensions
			double dX, dY, dZ;
			int n = ptX.length()-1;
			Point3d ptStart,ptEnd;
			ptStart =ptX[0]-vx*.5*bmMale[0].dD(vx);
			ptEnd = ptX[n]+vx*.5*bmMale[n].dD(vx);
			dX = abs(vx.dotProduct(ptStart-ptEnd));
			dY = dGapHorTop;


			// correct vector alignment as for a T-connection
			if (vy.dotProduct(bmFemale.ptCen()-bmMale[0].ptCen())<0)
				vy*=-1;
			if (vz.dotProduct(_ZW)<0)
				vz*=-1;
			vx = vy.crossProduct(-vz);		

			if (dHeightLath>0)
				dZ = dHeightLath;
			else
				dZ = abs(vz.dotProduct(ptX[0]-(bmFemale.ptCen()+vz*.5*bmFemale.dD(vz))))+dGuD+dTol;
			
			// create lath
			if (dX>0 && dY>0 && dZ>0)
			{
				Beam bmLath;
				bmLath.dbCreate((ptStart+ptEnd )/2, vx,vy,vz,dX,dY,dZ,0,-1,-1)	;
				bmAr.append(bmLath);
				
				bmLath.setMaterial("S10");
				bmLath.setColor(42);
				bmLath.setName("Schublatte");
				
				// assign to element group if possible
				if (bmMale.length()>0 && bmMale[0].element().bIsValid())
					bmLath.assignToElementGroup(bmMale[0].element(),true,0,'Z');
			}
			
		}


		
		dArProps.append(dRS);
		dArProps.append(dGapHorTop);
		dArProps.append(dTol);
		dArProps.append(dGapHorBottom);	
		nArProps.append(nColor );
		sArProps.append(sDimStyle);	
		
		bmAr[1] = bmFemale;
		for (int i=0;i<bmMale.length();i++)
		{
			bmAr[0] = bmMale[i];
			tslNew.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr,	nArProps, dArProps, sArProps);	
		}
		eraseInstance();
		return;
	}

// standards	
	Vector3d vecRY=_Pt4-_Pt3;
	vecRY.normalize();
	vecRY.vis(_Pt0,4);
	_Pt0.vis(2);
	Plane plB0X(_Pt0,_XF1);
	Plane plB0Z(_Pt0,_Beam1.vecZ());
	Vector3d vecRX=_X0.projectVector(plB0X);
	vecRX=vecRX.projectVector(plB0Z);
	Point3d p0=_L1.intersect(plB0X,0);
	
	vecRX.vis(_Pt0,1);
	p0.vis(6);


// verify dGapHorTop and set to readOnly
	if (_Beam.length()>2)
	{
		Point3d pt = _Beam[2].ptCen()-vecRX*.5*_Beam[2].dD(vecRX);
		pt.vis(2);
		double d = abs(vecRX.dotProduct(pt-_Pt0));
		if (d>dEps) dGapHorTop.set(d);
		dGapHorTop.setReadOnly(true);
		dTol.setReadOnly(true);
	}
		
	int nFound;
	String sProfName = _Beam1.name("profile");	sProfName.makeUpper();
	String sProfRound = T("|Round|");				sProfRound.makeUpper();
	for (int i=0; i<sTyp.length(); i++) {
		String sTypeName = sTyp[i];
		sTypeName.makeUpper();
		if (sTypeName== sProfName){
			dStD=dSteg[i];
			dGuD=dGurt[i];
			dRu=dRund[i];
			nFound=1;
		}
		else if (sProfRound == sProfName){
			Point3d p1=_Pt0+_X0*0.5*_Beam1.dW()-0.5*_Beam0.dW()*vecRX;
			Drill dr1(_Beam[1].ptCen()-_X1*_Beam[1].dL(),_Beam[1].ptCen()+_X1*_Beam[1].dL(),_Beam1.dW()/2);
			_Beam[0].addTool(Cut(_Beam[1].ptCen(),_Z1),1);
			_Beam0.addTool(dr1);
			nFound=2;
		}
	}
	Display dp(nColor);
	
	if (nFound==1)
	{
		Point3d p2,p3;
		Vector3d vz1 = _Beam1.vecZ(); vz1.vis(p0,2);
		double dProfH = _Beam1.dD(_Beam1.vecZ());
		p2=p0-(0.5*dProfH -dGuD)*vz1-(0.5*dStD+dRu*.5)*vecRX;
		p3=p0+(0.5*dProfH -dGuD)*vz1-(0.5*dStD+dRu*.5)*vecRX;
		p2.vis(7);
		p3.vis(6);
		
		Vector3d vec2,vec3;
		vec2=vecRX.rotateBy(45,vecRY);
		vec3=vecRX.rotateBy(-45,vecRY);
		//vec2.vis(p2,2);
		//vec3.vis(p3,2);
		Cut ct1(p0-vecRX*(dRS+0.5*dStD),vecRX);
		_Beam0.addTool(ct1,1);	
		Cut ct2(p2,vec2);
		_Beam0.addTool(ct2,0);
		Cut ct3(p3,vec3);
		_Beam0.addTool(ct3);	
		
		// beamcut bottom
		BeamCut bc1(p2,vecRY,vecRX,_Beam1.vecZ(),_Beam1.solidLength(),_Beam1.dW()*0.5-dRu-dStD*0.5+dGapHorBottom+.5*dRu,_Beam0.dH(),0,-1,-1);
		bc1.cuttingBody().vis(2);
		_Beam0.addTool(bc1);
		
		// beamcut top		
		BeamCut bc2;
		Point3d ptBc;
		if (_Beam.length()>2)
		{
			Vector3d vzBc = _Beam[2].vecD(_Z0);
			Point3d ptBc = _Beam[2].ptCen()-_Z1*.5*_Beam[2].dD(_Z1)-.5*vzBc *_Beam[2].dD(vzBc);
			
			bc2=BeamCut(ptBc,vecRY,vecRX,vzBc,2*dEps+_Beam2.solidLength(),_Beam[0].solidLength(),_Beam0.dH(),0,1,1);
		}
		else
		{
			ptBc=_Pt0-vecRX*dGapHorTop;
			ptBc = ptBc-_Beam1.vecZ()*(_Beam1.vecZ().dotProduct(ptBc-p3)+dTol);
			//ptBc = p3-_Beam1.vecZ()*dTol;
			double dL = abs(vecRX.dotProduct(p0-ptBc));
			bc2=BeamCut(ptBc,vecRY,vecRX,_Beam1.vecZ(),_Beam1.solidLength(),dL,_Beam0.dH(),0,1,1);		
			
		}
		ptBc.vis(6);
		//bc2.cuttingBody().vis(8);
		_Beam0.addTool(bc2);


/*
	if (dTol > 0) {
		BeamCut bc3(p3,vecRY,vecRX,_Beam1.vecZ(),
			_Beam1.solidLength(),
			_Beam1.dW() +(dGapHorBottom- .5*dRu) * 2 - dStD ,
			dTol,0,0,-1);
		_Beam0.addTool(bc3);
	}
*/	
	dWinkH=(_Beam1.dH()-2*(dGuD+dRu))*0.5;
	Plane plLi(_Pt0-_Y0*0.5*_Beam0.dW(),_Y0);
	Plane plRe(_Pt0+_Y0*0.5*_Beam0.dW(),_Y0);
	Line lP0(p0-vecRY*0.5*dStD,vecRY);
	
	
	/*Point3d pt[0];
	pt.append(p3-_X0*_X0.dotProduct(p3-_Pt0)-vz1*dTol);
	pt.append(p3-vz1*dTol);	
	pt.append(p0);
	pt.append(p2);	
	pt.append(p2-_X0*_X0.dotProduct(p2-_Pt0));
	PLine pl;
	for (int i=0;i< pt.length();i++)
		pl.addVertex(pt[i]);
	dp.draw(pl);*/
	
	// apply tools to sheets
	if (_Beam[0].element().bIsValid())
	{

		Element el = _Beam[0].element();
		Sheet sh[] = el.sheet(1);		

		ptBc=_Pt0-vecRX*dGapHorTop/2;
		ptBc = ptBc-_Beam1.vecZ()*(_Beam1.vecZ().dotProduct(ptBc-p3)+dTol);
		ptBc.vis(22);
		double dX = abs(vecRX.dotProduct(p0-ptBc));
		//bc2=BeamCut(ptBc,vecRY,vecRX,_Beam1.vecZ(),_Beam1.solidLength(),dX,_Beam0.dH(),0,1,1);	
		//bc2.addMeToGenBeamsIntersect(sh);				
		PLine plSub;
		plSub.createRectangle(LineSeg(ptBc-.5*vecRY*_Beam1.solidLength(),
											ptBc+.5*vecRY*_Beam1.solidLength()+vecRX*dX),vecRY,vecRX);
		plSub.vis(55);
		for (int s=0; s<sh.length(); s++)
			sh[s].joinRing(plSub,_kSubtract);
	}
	
	
}
else if (nFound == 0)
{
	_Beam[0].addToolStatic(Cut(_Pt0,_Z1),1);
	eraseInstance();
	return;	
	
}

/*
// lath exists, create extended beamcut
	if (_Beam.length()>2)
	{
		if (_Beam[2].vecX().isParallelTo(_Beam[1].vecX()))
		{
			double dL, dW, dH;
			dL = _Beam[2].solidLength();
			dW = .5*_Beam[2].dW();
			Point3d ptBc = _Beam[2].ptCen()-_Z1*dW;
			dW+= _Z1.dotProduct(p0-_Beam[2].ptCen());
			dH = _Beam[2].dH();
			
			BeamCut bc(ptBc,_X1,_Z1,_Y1,dL,dW,dH, 0,1,0);
			_Beam[0].addTool(bc);
			
		}
	}
*/

// visualization
	PlaneProfile pp0 = _Beam[0].realBody().shadowProfile(Plane(_Pt0,_X1));
	PlaneProfile pp1 = _Beam[1].envelopeBody().shadowProfile(Plane(_Pt0,_X1));
	pp0.intersectWith(pp1);
	dp.draw(pp0);









#End
#BeginThumbnail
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
,(/R-_P#%4;%*Q__9
`

#End
