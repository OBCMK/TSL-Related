#Version 7
#BeginDescription
Version 1.4   03.05.2007   th@hsbCAD.de
   - neuer Einfügemodus: wird keine ADT-Wand als Referenz gewählt, so kann ein
     Referenzpunkt gewählt werden und die Stellbretter werden wandunabhängig eingefügt
Version 1.3   23.11.2006   HemmeterM@LUXHAUS.de
  -Gruppenzugehörigkeit abgeändert
Version 1.2   12.08.2006   th@hsbCAD.de
   - Orientierung bei gespiegelten Bauteilen korrigiert
Version 1.1   07.06.2006   HemmeterM@LuxHaus.de
  - Gruppenbezeichnung 01 DG abgeändert
Version 1.0   17.02.2006   th@hsbCAD.de
   - erzeugt Stellbretter in Abhängigkeit von einer ADT-Wand, einer Dachfläche und Sparren
   - benötigt das TSL 'hsbStellbrettnut' in der aktuellen Zeichnung






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords roof; rafter; blocking
#BeginContents
// // ########################################################################
// Script			:  LUX-Stellbrett
// Description	:  creates blockings between a sset of rafters
// Author		: 		th@hsbCAD.de
// Date			: 	17.02.2006
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
//	
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 03.05.07 	th@hsbCAD.de	new insertion method: alternative selection of reference adt wall or grip
//
// #########################################################################

// basics and props
	int nDebugMaster = 0;
	U(1,"mm");
	
	PropDouble dThicknessBlocking(1,U(19), T("Thickness Blocking"));
	PropString sMat(1,"MSP",T("Material"));
	PropString sLabel(2,"",T("Label"));
	PropString sSublabel(3,"",T("Sublabel"));	

	PropDouble dDepth(2,U(5),T("Depth Blocking Groove"));		
	PropDouble dGapLength(3, U(0),T("Gap Depth"));		
	PropDouble dGapSide(4,U(0),T("Gap Side"));
	PropDouble dYOffsetBlocking(5,U(0), T("Horizontal Offset Blocking"));	
	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,6,T("Color"));	

	sSublabel.setDescription(T("Defines the property sublabel of the blocking."));
	sLabel.setDescription(T("Defines the property Label of the blocking."));
	dGapLength.setDescription(T("Defines an additional gap in length of the blocking groove"));
	dGapSide.setDescription(T("Defines an additional gap at the side of the blocking groove"));

	
// bOnInsert
	if(_bOnInsert)
	{	
		
		showDialogOnce();

		PrEntity ssE(T("|Select ADT Wall or press <Enter> to select insertion point|"), Wall());
		
		Entity ents[0];
		if(ssE.go())
			ents = ssE.set();	
		
		if (ents.length() < 1)
			_Pt0 = getPoint(T("|Select insertion point|"));
		else
			_Entity.append(ents[0]);	
	
		ERoofPlane erp = getERoofPlane();
  		_Entity.append(erp);


		// projected vector
		Vector3d vyN = erp.coordSys().vecY().crossProduct(_ZW).crossProduct(-_ZW);
		vyN.normalize();
		_Pt0.transformBy(-vyN * dYOffsetBlocking);


		PrEntity ssB(T("Select rafters"), Beam());
  		if (ssB.go()) 
   		_Beam = ssB.beamSet();

		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(6);
	
// get erp entity	and adt wall
	Entity entADT;
	ERoofPlane erp;
	for (int i=0; i<_Entity.length(); i++)
	{
		Entity ent= _Entity[i];
		if (ent.bIsKindOf(ERoofPlane()))
  			erp = (ERoofPlane)ent;	
		else if(ent.bIsKindOf(Wall()))
  			entADT = ent;	
	}
	
// stop
	if (!erp.bIsValid() || _Beam.length() < 2)
	{
		eraseInstance();
		return;	
	}

// declare standards
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = erp.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX(); vx.vis(_Pt0,1);
	vy=cs.vecY();vy.vis(_Pt0,1);
	vz=cs.vecZ();vz.vis(_Pt0,1);
	
// beams
	Beam bm[0];
	bm = _Beam;
		
// projected vector
	Vector3d vyN = vy.crossProduct(_ZW).crossProduct(-_ZW);
	vyN.normalize();
	vyN.vis(ptOrg, 2);

// find insertion point at adt wall
	if (entADT.bIsValid())
	{
		Body bd = entADT.realBody();
		Point3d ptBd[] = bd.extremeVertices(_ZW);
		PlaneProfile pp = bd.extractContactFaceInPlane(Plane(ptBd[0], _ZW), U(10));
		PLine plRing[] = pp.allRings();
		Point3d  ptMid;
		ptMid.setToAverage(plRing[0].vertexPoints(TRUE));
		Point3d ptX[] = plRing[0].intersectPoints(Line(ptMid, vyN));
		_Pt0 = ptX[0] - vyN * dYOffsetBlocking;
	}

// move to bottom of rafter
	Plane pnErp(ptOrg, vz);
	Line ln(_Pt0, _ZW);
	_Pt0 = ln.intersect(pnErp, - bm[0].dD(vz));
	_Pt0 .vis(1);
	
// sort rafters
	for (int i = 0; i < bm.length(); i++)
	{
		for (int r = 0; r < bm.length()-1; r++)
		{
			Beam bmAux;
			double dDist0 = vx.dotProduct(bm[r].ptCen() - ptOrg);
			double dDist1 = vx.dotProduct(bm[r+1].ptCen() - ptOrg);
			if (dDist0 > dDist1)
			{
				bmAux = bm[r];
				bm[r] = bm[r+1];
				bm[r+1] = bmAux;
			}
		}		
	}
	
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.draw(scriptName(),_Pt0, _XW, _YW, 0,0,_kDeviceX);	

// declare tsl props
	TslInst tsl;

	Vector3d vecUcsX = vx;
	Vector3d vecUcsY = vy;
	Entity lstEnts[0];
	Beam lstBeams[0];
	Point3d lstPoints[1];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstPropDouble.append(dDepth);
	lstPropDouble.append(dGapLength);
	lstPropDouble.append(dGapSide);

// group assignments
	Group gr0("05 Dachstuhl\\01 Stäbe-Hölzer\\01 Sparren-Blindsparren");
	Group gr1("05 Dachstuhl\\01 Stäbe-Hölzer\\05 Freie Objekte");						

// create blocking	
	if (dThicknessBlocking > 0){
		for (int r = 0; r < bm.length()-1; r++)
		{		
			double dDist = vx.dotProduct(bm[r+1].ptCen() - bm[r].ptCen());
			dDist = dDist - 0.5 * (bm[r+1].dD(vx)+bm[r].dD(vx));
			
			if (dDist > U(20))
			{	
				Point3d ptBlockingCen = (bm[r].ptCen() + bm[r+1].ptCen())/2;	
				ptBlockingCen.transformBy(vyN * vyN.dotProduct(_Pt0 - ptBlockingCen));	
				ptBlockingCen.transformBy(_ZW * (_ZW.dotProduct(_Pt0 - ptBlockingCen)));
				
				if (nDebugMaster)
				{							
					Body bdBlocking(ptBlockingCen, vx, vy, vz, dDist, dThicknessBlocking, bm[0].dD(vz),0,-1,1);
					dp.draw(bdBlocking);
				}
				else
				{
					Beam bmBlocking;
					bmBlocking.dbCreate(ptBlockingCen, vx, vy, vz, dDist, dThicknessBlocking, bm[0].dD(vz),0,-1,1);
					bmBlocking.setColor(nColor);
					bmBlocking.setName("Stellbrett");
					bmBlocking.setMaterial(sMat);
					bmBlocking.setLabel(sLabel);
					bmBlocking.setSubLabel(sSublabel);					
					gr0.addEntity(bmBlocking);
					gr1.addEntity(bmBlocking);
					bmBlocking.setMaterial("NH");					
					
					for(int t = r; t < r+2; t++)// left and right
					{
						lstBeams.setLength(0);
						lstBeams.append(bmBlocking);
						lstBeams.append(bm[t]);
						tsl.dbCreate("hsbStellbrettnut", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
							lstPropInt, lstPropDouble,lstPropString );	
					}
				}
				
			}
		}
	}// end if blocking thickness

	
// erase
	if (!nDebugMaster)
	eraseInstance();






#End
#BeginThumbnail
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
)4`%`!0`4`?_9
`





#End
