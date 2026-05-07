#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
21.10.2009  -  version 1.1

























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl takes care of the nailing of the facade materials. Each material has some specific nailing positions
/// </summary>

/// <insert>
/// 
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.01" date="21.10.2009"></version>

/// <history>
/// AS - 1.00 - 19.10.2009 -	Pilot version
/// AS - 1.01 - 21.10.2009 -	Add a filter on labels
/// </history>
double dEps = U(.1,"mm");

String arSMaterial[0];								String arSNailPosition[0];				double arDToEdge[0];
arSMaterial.append("Panelbräda P81");			arSNailPosition.append("50;70");		arDToEdge.append(U(0));		// CL - horizontal - zn3
arSMaterial.append("Funkispanel");				arSNailPosition.append("25;55");		arDToEdge.append(U(0));		// CF - vertical - zn3
arSMaterial.append("Underbräda 21x145");		arSNailPosition.append("73");		arDToEdge.append(U(0));		// CC - vertical - zn3
arSMaterial.append("Lockläkt");					arSNailPosition.append("23");		arDToEdge.append(U(0));		// CC - vertical - zn4
arSMaterial.append("Underbräda 15x86");		arSNailPosition.append("43");		arDToEdge.append(U(0));		// CA - vertical - zn3
arSMaterial.append("Överbräda");				arSNailPosition.append("30;50");		arDToEdge.append(U(0));		// CA - vertical - zn4

// tool index
int nToolingIndex = 1;

// filter GenBeams with label
PropString sFilterLabel(0,"",T("Filter sheets with label"));
String sFLabel = sFilterLabel + ";";
String arSFLabel[0];
int nIndexLabel = 0; 
int sIndexLabel = 0;
while(sIndexLabel < sFLabel.length()-1){
	String sTokenLabel = sFLabel.token(nIndexLabel);
	nIndexLabel++;
	if(sTokenLabel.length()==0){
		sIndexLabel++;
		continue;
	}
	sIndexLabel = sFilterLabel.find(sTokenLabel,0);

	arSFLabel.append(sTokenLabel);
}

// distance to edge of zone 2
PropDouble dToEdgeZn02(0, U(0), T("Distance to edge of spikregel"));

// display representation to draw the obejct in
PropString sDispRep(1, _ThisInst.dispRepNames(), T("|Draw in display representation|"));

// insert
if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	showDialogOnce("|_Default|");
	return;
}

// check if element is selected or deleted
if( _bOnElementDeleted || _Element.length()==0 ){
	eraseInstance();
	return;
}

// get the selected wall
ElementWallSF el = (ElementWallSF)_Element[0];
if( !el.bIsValid() ){
	eraseInstance();
	return;
}

// remove duplicates
TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	
	if( tsl.scriptName() == _ThisInst.scriptName() && tsl.handle() != _ThisInst.handle() )
		tsl.dbErase();
}

// coordinate system of this element
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

// sheets
Sheet arSh[] = el.sheet();
Sheet arShZn02[0];
Sheet arShZn03[0];
Sheet arShZn04[0];

// sort sheeting per zone
for( int i=0;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	if( arSFLabel.find(sh.label()) != -1 ){
		// filter labels: do nothing; sheet not added
	}
	else if( sh.myZoneIndex() == 2 ){//Spikregel
		arShZn02.append(sh);
	}
	else if( sh.myZoneIndex() == 3 ){
		arShZn03.append(sh);
	}
	else if( sh.myZoneIndex() == 4 ){
		arShZn04.append(sh);
	}
	else{
		
	}
}
// merge 2 arrays
Sheet arShToNail[0];
arShToNail.append(arShZn03);
arShToNail.append(arShZn04);

// find points to nail
Point3d arPtToNail[0];
int arNZoneIndex[0];
// list of materials which can not be found in list at the top
String arSMaterialsToAdd[0];
// run through all spikregel
for( int i=0;i<arShZn02.length();i++ ){
	Sheet shZn02 = arShZn02[i];
	Body bdShZn02 = shZn02.realBody();
	
	//Coordsys of sheet in zone 2
	Point3d pt02 = shZn02.ptCen();
	Vector3d vx02 = shZn02.vecY();
	Vector3d vy02 = shZn02.vecX();
	if( bdShZn02.lengthInDirection(vx02) < bdShZn02.lengthInDirection(vy02) ){
		vx02 = shZn02.vecX();
		vy02 = shZn02.vecY();
	}
	Vector3d vz02 = vx02.crossProduct(vy02);
	CoordSys cs02(pt02, vx02, vy02, vz02);
	cs02.vis();
	
	Point3d ptMinShZn02 = bdShZn02.ptCen() - vx02 * (.5 * bdShZn02.lengthInDirection(vx02) - dToEdgeZn02); ptMinShZn02.vis(2);
	Point3d ptMaxShZn02 = bdShZn02.ptCen() + vx02 * (.5 * bdShZn02.lengthInDirection(vx02) - dToEdgeZn02); ptMaxShZn02.vis(3);
	Plane pnZn02(pt02, vy02);
	
	for( int j=0;j<arShToNail.length();j++ ){
		Sheet shToNail = arShToNail[j];
		Body bdShToNail = shToNail.realBody();
		
		//Coordsys of sheet
		Point3d ptSh = shToNail.ptCen();
		Vector3d vxSh = shToNail.vecY();
		Vector3d vySh = shToNail.vecX();
		if( bdShToNail.lengthInDirection(vxSh) < bdShToNail.lengthInDirection(vySh) ){
			vxSh = shToNail.vecX();
			vySh = shToNail.vecY();
		}
		Vector3d vzSh = vxSh.crossProduct(vySh);
		CoordSys csSh(ptSh, vxSh, vySh, vzSh);
		csSh.vis();
		
				
		String sMaterial = shToNail.material();
		int nMaterialIndex = arSMaterial.find(sMaterial);
		if( nMaterialIndex < 0 ){
			if( arSMaterialsToAdd.find(sMaterial) == -1 ){
				arSMaterialsToAdd.append(sMaterial);
				reportMessage(TN("|Material not found! - |") + sMaterial);
			}
			continue;
		}
		
		// zone index
		int nZoneIndex = shToNail.myZoneIndex();		
		double dToEdge = arDToEdge[nMaterialIndex];
		
		// 
		if( vxSh.isPerpendicularTo(vy02) )
			continue;
		
		// reference point for position nailing
		Point3d ptReference = ptSh + vySh * .5 * bdShToNail.lengthInDirection(vySh);
		
		// extremes
		Point3d ptMinSh = bdShToNail.ptCen() - vxSh * (.5 * bdShToNail.lengthInDirection(vxSh) - dToEdge); ptMinShZn02.vis(2);
		Point3d ptMaxSh = bdShToNail.ptCen() + vxSh * (.5 * bdShToNail.lengthInDirection(vxSh) - dToEdge); ptMaxShZn02.vis(3);

		// find the nail positions
		String sNailPosition = arSNailPosition[nMaterialIndex];
		double arDNailPosition[0];
		int nIndex = 0;
		while( TRUE ){
			String sToken = sNailPosition.token(nIndex);
			if( sToken == "" || nIndex > 2 )
				break;
			
			// add this token
			arDNailPosition.append(sToken.atof());
			
			// get next
			nIndex++;
		}
		
		for( int k=0;k<arDNailPosition.length();k++ ){
			double dNailPosition = arDNailPosition[k];
			ptReference -= vySh * dNailPosition;
			Line lnShToNail(ptReference, vxSh);
			
			Point3d ptToNail = lnShToNail.intersect(pnZn02, 0);
			
			if( (vx02.dotProduct(ptToNail - ptMinShZn02) * vx02.dotProduct(ptToNail - ptMaxShZn02)) > 0 )continue;
			if( (vxSh.dotProduct(ptToNail - ptMinSh) * vxSh.dotProduct(ptToNail - ptMaxSh)) > 0 )continue;
			
			arPtToNail.append(ptToNail);
			arNZoneIndex.append(nZoneIndex);
		}
	}
}

// add special context menu action to trigger the regeneration of the constuction
String sTriggerAddNailZn03 = T("Add nail to zone 3");
addRecalcTrigger(_kContext, sTriggerAddNailZn03 );
String sTriggerAddNailZn04 = T("Add nail to zone 4");
addRecalcTrigger(_kContext, sTriggerAddNailZn04 );
String sTriggerRemoveNail = T("Remove nail");
addRecalcTrigger(_kContext, sTriggerRemoveNail );

if( _kExecuteKey==sTriggerAddNailZn03 ){
	_PtG.append(getPoint(T("Select a point to add to zone 3")));
	_Map.setInt((_PtG.length() - 1), 3);
}

if( _kExecuteKey==sTriggerAddNailZn04 ){
	_PtG.append(getPoint(T("Select a point to add to zone 4")));
	_Map.setInt((_PtG.length() - 1), 4);
}

if( _kExecuteKey==sTriggerRemoveNail ){
	Point3d ptToRemove = getPoint(T("Select a point to remove"));
	
	if( !_Map.hasInt( String(_PtG.length()-1) ) ){
		reportError(T("\nInternal error!\nIndexes don't match grippoints"));
	}
	
	Point3d arPtNailTmp[0];
	int arNZoneIndexFromNailTmp[0];
	for( int i=0;i<_PtG.length();i++ ){
		Point3d pt = _PtG[i];
		if( !_Map.hasInt(String(i)) )reportError(T("\nInternal error!\nIndex not found in map"));
		int nZone = _Map.getInt(String(i));
//		if( nZone != 3 ){
//			arPtNailTmp.append(pt);
//			arNZoneIndexFromNailTmp.append(nZone);
//			continue;
//		}
		
		if( Vector3d(pt - (ptToRemove + vzEl * vzEl.dotProduct(pt - ptToRemove))).length() > U(5) ){
			arPtNailTmp.append(pt);
			arNZoneIndexFromNailTmp.append(nZone);
		}
		else{
			//Point to remove is found
			
		}
	}
	
	_PtG.setLength(0);
	_PtG.append(arPtNailTmp);
	
	_Map = Map();
	for( int i=0;i<arNZoneIndexFromNailTmp.length();i++ ){
		_Map.setInt(String(i), arNZoneIndexFromNailTmp[i]);
	}
}
 

if( _PtG.length() == 0 ){
	_PtG.append(arPtToNail);

	_Map = Map();
	for( int i=0;i<arNZoneIndex.length();i++ ){
		_Map.setInt(String(i), arNZoneIndex[i]);
	}
}
else{
	_Pt0 = _PtG[0];
}

Point3d arPtToNailZn03[0];
Point3d arPtToNailZn04[0];

Display dp03(-1);
dp03.elemZone(el, 3, 'E');
dp03.textHeight(U(10));
dp03.showInDispRep(sDispRep);

Display dp04(-1);
dp04.elemZone(el, 4, 'E');
dp04.textHeight(U(10));
dp04.showInDispRep(sDispRep);

for( int i=0;i<_PtG.length();i++ ){
	Point3d pt = _PtG[i];
	if( !_Map.hasInt(String(i)) )reportError(T("\nInternal error!\nIndex not found in map"));
	int nIndex = _Map.getInt(String(i));

//	int nIndex = arNZoneIndexFromNail[i];
	
	if( nIndex==3 ){
		arPtToNailZn03.append(pt);
		dp03.draw("3", pt, vxEl, vyEl, 0, 0, _kDevice);
	}
	else if( nIndex==4 ){
		arPtToNailZn04.append(pt);
		dp04.draw("4", pt, vxEl, vyEl, 0, 0, _kDevice);
	}
	else{
		reportError(T("\nPoint at wrong zone"));
	}
}

if( arPtToNailZn03.length() > 0 ){
	ElemNailCluster elNailClusterForZn03( 3, arPtToNailZn03, nToolingIndex );
	el.addTool(elNailClusterForZn03);
}

if( arPtToNailZn04.length() > 0 ){
	ElemNailCluster elNailClusterForZn04( 4, arPtToNailZn04, nToolingIndex );
	el.addTool(elNailClusterForZn04);
}

assignToElementGroup(el,TRUE,0,'E');


#End
#BeginThumbnail

#End
