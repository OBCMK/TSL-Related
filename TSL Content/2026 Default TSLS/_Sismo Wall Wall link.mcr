#Version 8
#BeginDescription
This tsl allows walls that are set to not automatically cleanup, see each other for sismo connection anyway.

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl allows walls that are set to not automatically cleanup, see each other for sismo connection anyway.
/// </summary>

/// <insert Lang=en>
/// The user needs to select all the walls that need to be considered for wall wall intersection. Walls are considered intersecting if
/// their pline is intersecting. The property of the tsl called "Wall curve extension length" 
/// </insert>

/// <remark Lang=en>
/// If the debug property of the tsl is turned on, the connecting walls are visualized.
/// </remark>

/// <version  value="1.0" date="17may10" author="KR">Initial version</version>
/// <version  value="2.0" date="19may10" author="KR">Added context action to add walls. Also permanent display.</version>


U (1,"mm");

PropDouble pExtendDistance(0,U(100),T("|Wall curve extension length|"));

if( _bOnInsert ){
	
	PrEntity ssE(T("\n|Select a set of walls that require connections|"),Wall());
	if (ssE.go()) { 
		Entity ents[0]; ents = ssE.set(); 
		for (int i=0; i<ents.length(); i++) {
			Wall wll = (Wall)ents[i]; // cast the entity to a element 
			_Entity.append(wll);
		}
	}
	
	_Pt0 = getPoint(T("\n|Select location for Tsl instance|"));
	
	reportMessage(T("\n|Number of walls attached:| ")+_Entity.length());
	
	return;
		
}//end bOnInsert

String strAddWall = T("|Attach wall to the wall link|");
addRecalcTrigger(_kContext, strAddWall );
if (_kExecuteKey==strAddWall ) {
	PrEntity ssE(T("\n|Select a set of walls to include|"),Wall());
	int nCounter = 0;
	if (ssE.go()) { 
		Entity ents[0]; ents = ssE.set(); 
		for (int i=0; i<ents.length(); i++) {
			Wall wll = (Wall)ents[i]; // cast the entity to a element 
			_Entity.append(wll);
			nCounter ++;
		}
	}
	
	reportMessage(T("\n|Number of walls added:| "+nCounter));
}

String strRemoveWall = T("|Remove wall from the wall link|");
addRecalcTrigger(_kContext, strRemoveWall );
if (_kExecuteKey==strRemoveWall ) {
	PrEntity ssE(T("\n|Select a set of walls to remove|"),Wall());
	int nCounter = 0;
	if (ssE.go()) { 
		Entity ents[0]; ents = ssE.set(); 
		for (int i=0; i<ents.length(); i++) {
			Wall wll = (Wall)ents[i]; // cast the entity to a element 
			int nInd = _Entity.find(wll);
			if (nInd>=0) {
				_Entity[nInd] = Entity(); // just set to null entity
				nCounter ++;
			}
		}
	}
	
	reportMessage(T("\n|Number of walls removed:| "+nCounter));
}

Wall wlls[0];
for (int e=0; e<_Entity.length(); e++) {
	Wall wlli = (Wall)_Entity[e];
	if (wlli.bIsValid())
		wlls.append(wlli);
}

if( wlls.length()==0 ) {
	reportMessage("\nNo walls to be connected for "+scriptName()+". Tsl erased.");
	eraseInstance();
	return;
}

Map mpSet;
Point3d pntsConnections[0];
for (int w=0; w<wlls.length(); w++) {
	Wall wllw = wlls[w];
	
	// add the connections for wallw to the list
	for (int u=w+1; u<wlls.length(); u++) {
		Wall wllu = wlls[u];
		
		// find out if wllu connects with  wllw
		PLine plw = wllw.getPLine();
		plw.extend(pExtendDistance, FALSE);
		PLine plu = wllu.getPLine();
		plu.extend(pExtendDistance, FALSE);
		
		Point3d pnts[] = plw.intersectPLine(plu);
		if (pnts.length()==0)
			continue; // no intersection points found
			
		// keep track of connection points
		pntsConnections.append(pnts);

		Map mpConn;
		mpConn.setEntity("entThis",wllw);
		mpConn.setEntity("entOther",wllu);
		mpSet.appendMap("connection",mpConn);
	}
}
_Map.setMap("connection[]",mpSet);

// draw a cross at origin location
Display dp(-1);
double dSize = 0.5*pExtendDistance;
Vector3d vD1 = dSize*_XW+dSize*_YW;
Vector3d vD2 = -dSize*_XW+dSize*_YW;
PLine l1(_Pt0+vD1, _Pt0-vD1);
dp.draw(l1);
PLine l2(_Pt0+vD2, _Pt0-vD2);
dp.draw(l2);

// draw connection locations
for (int p=0; p<pntsConnections.length(); p++) {
	Point3d ptCen = pntsConnections[p];
	PLine plCir;
	plCir.createCircle(ptCen,_ZW,pExtendDistance);
	dp.draw(plCir);
}

if(_bOnDebug) {
	//String strFileName = _kPathDwg + "\\" + scriptName()+"_"+_ThisInst.handle()+".dxx";
	//	_Map.writeToDxxFile(strFileName);
}








#End
#BeginThumbnail

#End
