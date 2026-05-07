#Version 7
#BeginDescription
erzeugt aus einer oder mehreren geschlossenen Polylinien S‰geliniensegmente
in den gew‰hlten Zonen des Elementes
Version 1.0   21.03.2007   th@hsbCAD.de
   - Versetzmaﬂ je Zone erg‰nzt
Version 1.0   21.03.2007   th@hsbCAD.de


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords element;sawline
#BeginContents
// // ########################################################################
// Script			:  BF-PolyS‰gelinien
// Description	: creates satellite sawlines from a sset of plines in selected zomnes of an element
//					requires tsl "hsbS‰gelinie"
// Author		: th@hsbCAD.de
// Date			: 21.03.2007
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
//
//
// #########################################################################


// basics and props
	U(1,"mm");
	
	PropString sToolZones(3, "", T("Tooling Zones"));
	PropString sToolDepth(4, "", T("Depth"));
	PropString sOff(6, "", T("Offset"));
	PropString sToolingIndex(5, "", T("Tooling index"));
	sToolZones.setDescription(T("This option allows multiple entries. Seperate entries by ';'"));
	sToolDepth.setDescription(T("This option allows multiple entries. Seperate entries by ';'"));
	sOff.setDescription(T("This option allows multiple entries. Seperate entries by ';'"));
	sToolingIndex.setDescription(T("This option allows multiple entries. Seperate entries by ';'"));	
	
	
	String arSSide[]= {T("Left"),T("Right")};
	int arNSide[]={_kLeft, _kRight};
	PropString strSide(0,arSSide,T("Side"));
	int nSide = arNSide[arSSide.find(strSide,0)];

	String sArTurn[]= {T("Against course"),T("With course")};
	int nArTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
	PropString sTurn(1,sArTurn,T("Turning direction"));
	int nTurn = nArTurn[sArTurn.find(sTurn,0)];

	String sArShoot[]= {T("No"),T("Yes")};
	int nArShoot[]={_kNo, _kYes};
	PropString sShoot(2,sArShoot,T("Overshoot"));
	int nShoot = nArShoot[sArShoot.find(sShoot,0)];
	
	PropDouble dAngle(1,30,T("Angle"));
// on insert
	if (_bOnInsert)
	{
		showDialogOnce();	
		_Element.append(getElement());
		PrEntity ssE(T("Select closed pline(s)"), EntPLine());
		if (ssE.go())
		{
			Entity ents[0];
			ents = ssE.set();
			for (int i = 0; i < ents.length(); i++)
			{
				if (ents[i].bIsKindOf(EntPLine()))
					_Entity.append(ents[i]);
			}
		}
		return;
	}	
//end on insert________________________________________________________________________________

// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();	
	_Pt0 = ptOrg;
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);

	assignToElementGroup(el, TRUE,0, 'E');	
	
	
// get plines from _Entity
	PLine pl[0];
	for (int i=0; i<_Entity.length(); i++) 
	{
  		EntPLine epl = (EntPLine)_Entity[i];
		if (epl.bIsValid())
  			pl.append(epl.getPLine());
	}

	
// project to plane
	Vector3d vProj = _ZW;
	if (vy.isParallelTo(_ZW)) vProj = vz;
	for (int i=0; i<pl.length(); i++){ 
		pl[i].projectPointsToPlane(Plane(ptOrg, vz),vProj);
		
		pl[i].coordSys().vecZ().vis(pl[i].coordSys().ptOrg(),1);
	}
	
	
// set the flags if tooling needed in this zone
	int bOk = FALSE;
	int bDoZn[11];
	double dDepthZn[11];
	int nToolIndex[11];
	double dOffset[11];
	for (int i = 0; i < 11; i++)
	{
		//dDepthZn[i] = el.zone(i-5).dH();
		String sToken = sToolZones.token(i, ";")	;
		int nZn = sToken.atoi();
		sToken = sToolingIndex.token(i, ";")	;
		int nTIndex = sToken.atoi();
		
		String sTokenDepth = sToolDepth.token(i, ";");	
		double dDepth = sTokenDepth.atof();	
		
		sToken = sOff.token(i, ";");	
		double dOff = sToken.atof();				
		
		int nIndex = nZn + 5;
		if (nIndex != 5)
		{
			bDoZn[nIndex] = TRUE;
			if (dDepth != 0)
			{
				dDepthZn[nIndex] = dDepth;
				nToolIndex[nIndex] = nTIndex;
				dOffset[nIndex] = dOff ;
			}
			else
			{
				dDepthZn[nIndex] = el.zone(nZn).dH();
				nToolIndex[nIndex] = 1;
				dOffset[nIndex] = 0;
			}
			bOk = TRUE;	
		}
	}

// create sawlines selected zones or show debug info 
	for (int i = 0; i < 11; i++)
	{
		if (bDoZn[i])
		{
			for (int k = 0; k < pl.length(); k++)
			{
				int nZn = i - 5;
				PLine plZn = pl[k];
				PlaneProfile pp(pl[k]);
				pp.shrink(-dOffset[i]);
				PLine pl[] = pp.allRings();
				if (pl.length() > 0)
					plZn = pl[0];
				
				if (_bOnDebug)
				{
					plZn.projectPointsToPlane(Plane(el.zone(nZn).ptOrg(), vz),vz);
					Body bd(plZn, vz * dDepthZn[i] * abs(nZn)/nZn,1);
					bd.vis(i);
				}

				// declare tsl props
				TslInst tsl;	
				Vector3d vecUcsX = vx;
				Vector3d vecUcsY = vy;
				Beam lstBeams[0];
				Entity lstEnts[1];
				int lstPropInt[0];
				double lstPropDouble[0];
				String lstPropString[0];	
				Point3d lstPoints[0];	
					
				lstEnts[0] = el;
					
				lstPropInt.append(nZn);
				lstPropInt.append(nToolIndex[i]);
					
				lstPropString.append(strSide);
				lstPropString.append(sTurn);
				lstPropString.append(sShoot);
				lstPropDouble.append(dDepthZn[i]);					
				lstPropDouble.append(dAngle);
															
				Point3d pt[] = plZn.vertexPoints(FALSE);
				
				// identify inside/outsie dependent from users drawing direction
				Point3d ptMid;
				ptMid.setToAverage(pt);
				ptMid.vis(3);
				int nFlip = 1;
				if (pt.length() > 1)
				{
					Vector3d vxP = pt[1] - pt[0];	vxP.normalize();  vxP.vis(pt[0],3);	
					Vector3d vyP = vz.crossProduct(vxP);vyP.vis(pt[0],2);	
					if (vyP.dotProduct(ptMid - pt[0]) < 0)
						nFlip *= -1;
				}
				if (nFlip == -1 && lstPropString[0] == arSSide[0])
					lstPropString[0] = arSSide[1];
				else if (nFlip == -1 && lstPropString[0] == arSSide[1])
					lstPropString[0] = arSSide[0];				

				for (int p = 0; p < pt.length()-1; p++)
				{
					lstPoints.setLength(0);
					lstPoints.append((pt[p] + pt[p+1])/2);
					lstPoints.append(pt[p]);
					lstPoints.append(pt[p+1]);												
					tsl.dbCreate("hsbS‰gelinie", vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, 
						lstPropInt, lstPropDouble, lstPropString); // create new instance	
				}
			}// next k
		}//endif bDoZn
	}//next i
	eraseInstance();
	
		
		
		
		
			
	

#End
#BeginThumbnail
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
)`"@`H`*`/__9
`

#End
