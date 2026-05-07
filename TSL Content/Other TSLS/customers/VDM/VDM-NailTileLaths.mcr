#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
02.03.2010  -  version 1.6




























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Tsl to create nail clusters on tile laths
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.06" date="02.03.2010"></version>

/// <history>
/// 1.00 - 05.02.2010 - 	Pilot version
/// 1.01 - 07.02.2010 -	Use elemItem instead of ElemNailCluster; add offset for visualization
/// 1.02 - 10.02.2010 -	Assign to element, layer E5, recalculate contact plane for each tile
/// 1.03 - 10.02.2010 -	Nailing in angled counterbatten in middle of area, ignore area's < 500mm2
/// 1.04 - 15.02.2010 -	Renamed output to NailPositions, combine tile laths at the same elY position
/// 1.05 - 19.02.2010 -	Cleanup tsl
/// 1.06 - 02.03.2010 - 	Set reference to top of tile lath
/// </hsitory>

double dEps = Unit (0.1,"mm");//script uses mmX

double dMinimumArea = U(500);

PropDouble dOffsetY(0, U(24), T("Offset symbol"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	if (_kExecuteKey=="")
		showDialog();
	
	PrEntity ssE(T("|Select a set of elements|"), Element());
	if( ssE.go() ){
		Element arEl[] = ssE.elementSet();
		
		String strScriptName = "VDM-NailTileLaths"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Element lstElements[1];
		Point3d lstPoints[0];
		
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arEl.length();i++ ){
			Element el = arEl[i];
			
			TslInst arTsl[] = el.tslInst();
			for( int j=0;j<arTsl.length();j++ ){
				TslInst tsl = arTsl[j];
				if( tsl.scriptName() == strScriptName )
					tsl.dbErase();
			}
			
			lstElements[0] = el;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	
	return;
	eraseInstance();
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}


if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

// display
Display dp(1);

// selected element
Element el = _Element[0];

assignToElementGroup(el, TRUE, 5, 'E');

// coordinate system
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

// position of zone 5
ElemZone elZn5 = el.zone(5);
Point3d ptZn5 = elZn5.coordSys().ptOrg();
ptZn5.vis();

_Pt0 = ptZn5;

// line to order points
Line lnX(ptZn5, vxEl);
Line lnY(ptZn5, vyEl);
Line lnZ(ptZn5, vzEl);

// get all tiles
Sheet arShTileTmp[] = el.sheet(5);
Sheet arShTile[0];
for( int i=0;i<arShTileTmp.length();i++ )
	if( abs(abs(vxEl.dotProduct(arShTileTmp[i].vecD(vxEl))) - 1) < dEps )
		arShTile.append(arShTileTmp[i]);

// order tile laths
for(int s1=1;s1<arShTile.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( vyEl.dotProduct(arShTile[s11].ptCen() - arShTile[s2].ptCen()) < 0 ){
			arShTile.swap(s2, s11);
			s11=s2;
		}
	}
}

// get genbeams to nail on; counter batten and beams
GenBeam arGBmNail[0];
Beam arBm[] = el.beam();
for( int i=0;i<arBm.length();i++ )
	arGBmNail.append(arBm[i]);
Sheet arShZn4[] = el.sheet(4);
for( int i=0;i<arShZn4.length();i++ )
	arGBmNail.append(arShZn4[i]);

// nail tiles
for( int i=0;i<arShTile.length();i++ ){
	Sheet shTile = arShTile[i];
	Point3d ptSh = shTile.ptCen(); 
	Body bdSh = shTile.envelopeBody(FALSE, TRUE);
	
	// combine it with tile laths at the same height
	for( int j=i+1;j<arShTile.length();j++ ){
		Sheet shNext = arShTile[j];
		Point3d ptShNext = shNext.ptCen();
		if( abs(vyEl.dotProduct(ptShNext - ptSh)) < dEps ){
			bdSh.addPart(shNext.envelopeBody(FALSE, TRUE));
			i=j;
		}
		else{
			break;
		}
	}
	bdSh.ptCen().vis(i);
//bdSh.vis();
	Point3d arPtSh[] = bdSh.allVertices();
	Point3d arPtShZ[] = lnZ.orderPoints(arPtSh);
	if( arPtShZ.length() == 0 )
		continue;
	
	// plane at the back of zone 5, used to find contact faces for nailing
	Plane pnContact(arPtShZ[0], vzEl);
	
	PlaneProfile ppTile = bdSh.extractContactFaceInPlane(pnContact, U(1));
//ppTile.vis(1);
	
	// find nail locations
	Point3d arPtNail[0];
	for( int j=0;j<arGBmNail.length(); j++ ){
		GenBeam gBm = arGBmNail[j];
		
		PlaneProfile pp = gBm.envelopeBody(FALSE, TRUE).extractContactFaceInPlane(pnContact, U(1));
//pp.vis();
		if( pp.area() > 0 ){
			pp.intersectWith(ppTile);
			
			// check if it is a valid area
			if( pp.area() < dMinimumArea )
				continue;
			
			Point3d arPtGrip[] = pp.getGripVertexPoints();
			Point3d arPtGripX[] = lnX.orderPoints(arPtGrip);
			if( arPtGripX.length() < 2 )
				continue;
			
			Point3d ptMiddle = 0.5 * (arPtGripX[0] + arPtGripX[arPtGripX.length() - 1]);
			
			Point3d arPtArea[] = pp.getGripEdgeMidPoints();
			arPtArea.append(arPtGrip);
			Point3d arPtAreaY[] = lnY.orderPoints(arPtArea);
			
			if( arPtAreaY.length() > 0 ){
				Point3d ptNail = ptMiddle + vyEl * vyEl.dotProduct(arPtAreaY[arPtAreaY.length() - 1] - ptMiddle);
				arPtNail.append(ptNail);
			}
		}
	}
	
	if( arPtNail.length() < 1 )
		continue;

	for( int j=0;j<arPtNail.length();j++ ){
		Point3d pt = arPtNail[j];
		pt -= vyEl * dOffsetY;
		PLine pl(vzEl);
		pl.createCircle(pt, vzEl, U(4));
		dp.draw(pl);
	}

	Map mapToNail;
	mapToNail.setPoint3dArray("NailPositions", arPtNail);
	ElemItem ei(5, "NailPositions", arPtNail[0], vzEl, mapToNail);
	ei.setShow(_kNo);
	el.addTool(ei);
}















#End
#BeginThumbnail



#End
