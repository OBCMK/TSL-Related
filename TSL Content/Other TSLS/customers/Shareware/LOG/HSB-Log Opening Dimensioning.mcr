#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
16.06.2009  -  version 1.0
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Applies dimension lines to log walls
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// <remark Lang=en>
/// Put range to 0 to ignore the range
/// </remark>

/// <version  value="1.00" date="16.06.2009"></version>

/// <history>
/// AS - 1.00 - 16.06.2009 - Pilot version
/// </history>

//Dimension style
PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

//Offset to element
PropDouble dOffsetDimLine(0, U(300), T("|Offset dimension line|"));

//Dimension object
String arSDimensionObject[] = {
	T("|Opening|")
};
PropString sDimensionObject(1, arSDimensionObject, T("|Dimension object|"), 1);

//Insert
if( _bOnInsert ){
	_Viewport.append(getViewport(T("|Select a viewport|")));
	//Show dialog
	showDialog();
	return;
}

//is there a viewport selected..?
if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}

//Get the selected viewport
Viewport vp = _Viewport[0];
//Get the element
Element elInVp = vp.element();
//Is it a valid element..?
if( !elInVp.bIsValid() )
	return;

//Resolve properties
int nDimensionObject = arSDimensionObject.find(sDimensionObject, 1);

//Transformations
CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Display dp(-1);
dp.dimStyle(sDimStyle, ps2ms.scale());

//CoordSys world
CoordSys csWorld(_PtW, _XW, _YW, _ZW);

//Cast it into a log
ElementLog elLog = (ElementLog)elInVp;
//Is it a valid element..?
if( !elLog.bIsValid() )
	return;

//CoordSys
CoordSys csLog = elLog.coordSys();
Point3d ptLog = csLog.ptOrg();
Vector3d vxLog = csLog.vecX();
Vector3d vyLog = csLog.vecY();
Vector3d vzLog = csLog.vecZ();

//Lines to order
Line lnX(ptLog, vxLog);
Line lnY(ptLog, vyLog);

//Opening
Opening arOp[] = elLog.opening();

if( nDimensionObject == 0 ){//Opening
	for( int i=0;i<arOp.length();i++ ){
		PLine plOp = arOp[i].plShape();
		Point3d arPtDim[] = plOp.vertexPoints(TRUE);
		
		Vector3d arVxDimLine[] = {vxLog, vyLog};
		Vector3d arVyDimLine[] = {vyLog, -vxLog};
		Vector3d arVOffset[] = {-vyLog, -vxLog};
		for( int j=0;j<arVxDimLine.length();j++ ){
			Vector3d vxDimLine = arVxDimLine[j];
			Vector3d vyDimLine = arVyDimLine[j];
			Vector3d vOffset = arVOffset[j];
			
			Point3d ptDimLine = Body(plOp, vzLog).ptCen();
	
			//Order dimension points
			Line lnDimX(ptDimLine, vxDimLine);
			Point3d arPtThisDim[] = lnDimX.projectPoints(arPtDim);
			arPtThisDim = lnDimX.orderPoints(arPtThisDim);
			if( arPtThisDim.length() < 2 )
				return;
			
			//Create dimension line and dim
			DimLine dimLine(ptDimLine + vOffset * dOffsetDimLine, vxDimLine, vyDimLine);
			Dim dim(dimLine, arPtThisDim, "<>", "<>", _kDimPar, _kDimNone);
			dim.setReadDirection(-vxLog+vyLog);
			//Transform the dimension line
			dim.transformBy(ms2ps);
			//Draw the dimension line
			dp.draw(dim);
		}
	}
}

#End
#BeginThumbnail

#End
