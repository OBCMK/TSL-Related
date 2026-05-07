#Version 7
#BeginDescription
Version 1.2   24.02.2006   kr@hsb-cad.com: bugfix: only stretch on element constructed
Version 1.1   03.01.2005   th@hsbCAD.de
DE
   - vertikale Lage des Schwalbenschwanzes an Stabachse ausgerichtet
EN
   - vertical Location of Dove oriented on X-Axis of male beam
Version 1.0   th@hsbCAD.de
EN
   - creates a dovetail connection between a log wall and non parallel beams
DE
   - erzeugt eine Schwalbenschwanzverbindung zwischen einer Blockwand und 
     einer Auswahl an Balken

provided by hsbSystems gmbh
Version 1.1   31.08.2005   th@hsbCAD.de
EN
   - enhancement on beam split
DE
   - Verbesserung beim Teilen der Bohlen
Version 1.0   09.08.2005   th@hsbCAD.de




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
	PropDouble dXWidth(0, U(50), T("Dove Width"));
	PropDouble dYOff(1, U(20), T("Dove Offset"));
	PropDouble dZDepth(2, U(25), T("Dove Depth"));
	PropDouble dAlfa(4, U(3), T("Angle"));


	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement(T("Select Element")));
		PrEntity ssB(T("Select Beam(s)"), Beam());
	  if (ssB.go()) 
	    _Beam.append(ssB.beamSet());
		showDialog();
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// find out if we can stretch the beams by updating tools
int nStretchBeam = _kStretchOnInsert;
if (_bOnElementConstructed) {
	nStretchBeam = _kStretchOnToolChange;
}

// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	_Pt0 = ptOrg;
	
	Beam bm0[0];
	for (int i = 0; i < _Beam.length(); i++)
		if (!_Beam[i].vecX().isParallelTo(vx))
			bm0.append(_Beam[i]);
	

// log beams
	Beam bm1[0];
	bm1 = el.beam();
	_Beam.append(bm1);
	
// connection
	
	int bOnIcon[0];
	for (int i = 0; i < bm0.length(); i++){
		Vector3d vxC, vyC, vzC;
		Point3d ptX;
		Plane pn;
		if (vz.dotProduct(bm0[i].ptCen() - ptOrg) < 0){
			vxC =vz;	
			pn = Plane(ptOrg - el.zone(0).dH() * vz, vz);			
		}
		else{
			vxC = -vz;
			pn = Plane(ptOrg, -vz);
		}
		vzC = vy;
		vyC = vzC.crossProduct(vxC);
		ptX = Line(bm0[i].ptCen(), bm0[i].vecX()).intersect(pn,dZDepth);
		
		Point3d ptXFace = Line(bm0[i].ptCen(), bm0[i].vecX()).intersect(pn,0);
		ptX = ptX - vy * vy.dotProduct(ptX - ptXFace);
		
		ptXFace.vis(3);
		
		vxC.vis(ptX,1);				
		vyC.vis(ptX,3);		
		vzC.vis(ptX,150);	
		
		// display
		Display dp(nColor);
		PLine pl(vy);
		pl.addVertex(ptX - vyC * 0.5 * bm0[i].dD(vyC));
		pl.addVertex(ptX - vyC  * 0.5 * dXWidth);
		pl.addVertex(ptX - vyC  * 0.7 * dXWidth + vxC * dZDepth);
		pl.addVertex(ptX + vyC  * 0.7 * dXWidth + vxC * dZDepth);
		pl.addVertex(ptX + vyC  * 0.5 * dXWidth);	
		pl.addVertex(ptX + vyC  * 0.5 * bm0[i].dD(vyC));	
		pl.transformBy(- vxC * dZDepth);
		dp.draw(pl);
		
		
		bm0[i].addTool(Cut(ptX, vxC), nStretchBeam );
		Body bdC(bm0[i].envelopeBody());
		Dove dv0(ptX - vxC * dZDepth - vzC * 0.5 * bm0[i].dD(vzC), vyC, -vzC, vxC, dXWidth, bm0[i].dD(vzC) - dYOff, dZDepth, dAlfa,_kMaleEnd);
		bm0[i].addTool(dv0);	
		Dove dv1(ptX - vxC * dZDepth + vzC * 0.5 * bm0[i].dD(vzC), vyC, vzC, vxC, dXWidth, bm0[i].dD(vzC) - dYOff, dZDepth, dAlfa,_kMaleEnd);
		bm0[i].addTool(dv1);	
		Beam bmC[0];
		for (int k = 0; k < bm1.length(); k++)
			if (bm1[k].envelopeBody().hasIntersection(bdC))
				bmC.append(bm1[k]);


		for (int k = 0; k < bmC.length(); k++){
			bmC[k].ptCen().vis(2);
			dv1.setEndType(_kFemaleSide);
			//if (k!= bmC.length()-1){
			if(ptX.Z() >= bmC[k].ptCen().Z()){
				bmC[k].addTool(dv1);
			}
			dv0.setEndType(_kFemaleSide);
			//if (k!= 0){
			if(ptX.Z() <= bmC[k].ptCen().Z()){
				bmC[k].addTool(dv0);
			}
		}		
		
		
	}
	

	




#End
#BeginThumbnail

#End
