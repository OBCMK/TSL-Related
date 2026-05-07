#Version 8
#BeginDescription
Draw the blocks of a MVBlock definition at the T intersection of 2 beams.

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// T connection Tsl that has a MVBlock name as property. From this MVBlock reference 2 specific blocks are used:
/// the blockname that ends with _M and the one that ends with _P.  These Blocks are drawn at the intersection of the
/// 2 beams. One in model view, the other in plan view.
/// A cut is added, with a cutback value to the primary beam of the T connection.
/// </summary>

/// <insert Lang=en>
/// Since this is a T type, the automatic beam couples selection can be used. If the Tsl is inserted with an execute key,
/// the execute key will be used as default MVBlock name.
/// </insert>

/// <remark Lang=en>
/// The block is aligned on the surface of the second beam but with the vectors of the primary beam.
/// </remark>

/// <version  value="1.0" date="30june2010" author="KR"></version>


String arMvBlockNames = MvBlockDef().getAllEntryNames();

// in case the tsl is fired with an execute key, use the key as default property value
int nIndex = 0;
if (_kExecuteKey.length()!=0) {
	nIndex = arMvBlockNames.find(_kExecuteKey,0);
}

// define a property with the names of the MvBlockDef entry names.
PropString pMvBlockDef(0, arMvBlockNames, T("|MvBlockDef name|"),nIndex);

if (_bOnDebug) reportMessage("\n\n === Firing \""+scriptName()+"\" with MvBlock \""+pMvBlockDef+"\"");

// define property for cutback
PropDouble pCutBack(0, U(25,1), T("|Cutback|"));

PropDouble pScaleX(1, 1, T("|Scale X|"));
pScaleX.setFormat(_kNoUnit);
PropDouble pScaleY(2, 1, T("|Scale Y|"));
pScaleY.setFormat(_kNoUnit);
PropDouble pScaleZ(3, 1, T("|Scale Z|"));
pScaleZ.setFormat(_kNoUnit);

MvBlockDef mvdToUse(pMvBlockDef); // constructor with a MvBlockDef name

// The MvBlockDef refers to some Blocks.
String arBlockNames[] = mvdToUse.getAllBlocksReferenced();
if (arBlockNames.length()==0) {
	reportMessage("\nError in "+scriptName()+". No blocks found for mvblock "+mvdToUse.entryName());
	return; 
}

// find the plan block name and the model block name with vrez convention: model ends with _M
String strModelBlock;
String strPlanBlock;
for (int v=0; v<arBlockNames.length(); v++) {
	String strBlock = arBlockNames[v];
	String strRight2 = strBlock.right(2).makeUpper();
	if (strRight2 =="_M") {
		strModelBlock = strBlock;
	}
	else if (strRight2 =="_P") {
		strPlanBlock = strBlock;
	}
}

if (strModelBlock.length()==0) {
	strModelBlock = arBlockNames[0];
	if (_bOnDebug) reportMessage("\nWarning in "+scriptName()+". No model block found. Use "+strModelBlock);
}
if (strPlanBlock.length()==0) {
	strPlanBlock= strModelBlock;
	if (_bOnDebug) reportMessage("\nWarning in "+scriptName()+". No plan block found. Use "+strPlanBlock);
}

{ // add the Cut to the beam
	// _Z1 is _Beam1 face normal most aligned with _X0
	Point3d ptCut = _Pt0-pCutBack*_Z1;
	Cut ct(ptCut,_Z1);
	_Beam0.addTool(ct, _kStretchOnInsert);
}

// define block location and direction
	Vector3d vecBX = -_Z1; // _Z1 is contact face normal
	Vector3d vecBZ = _Zf; // _Zf is on _Beam1 face and in plane _X0,_Z0
	Vector3d vecBY = vecBZ.crossProduct(vecBX);
	vecBZ.normalize();
	
	Plane plContact(_Pt0,_Z1);
	Line lnCenterBottom(_Pt0-0.5*_H0*_Z0, _X0);
	
	Point3d ptBlock = lnCenterBottom.intersect(plContact,0);
	vecBX.vis(ptBlock);
	vecBY.vis(ptBlock);
	vecBZ.vis(ptBlock);

{ // draw the model block
	Display dp(-1);
	
	// do not show model block in plan view
	dp.addHideDirection(_ZW);
	dp.addHideDirection(-_ZW);
	
	Block blck(strModelBlock);
	dp.draw(blck,ptBlock,vecBX*pScaleX, vecBY*pScaleY, vecBZ*pScaleZ);
	if (_bOnDebug) reportMessage("\nWill use model block: "+strModelBlock);
}

{ // draw the plan block
	Display dp(-1);
	
	// only show plan block in plan view
	dp.addViewDirection(_ZW);
	dp.addViewDirection(-_ZW);
	
	Block blck(strPlanBlock);
	dp.draw(blck,ptBlock,vecBX*pScaleX, vecBY*pScaleY, vecBZ*pScaleZ);
	if (_bOnDebug) reportMessage("\nWill use plan block: "+strPlanBlock);
}




#End
#BeginThumbnail

#End
