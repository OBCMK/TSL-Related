#Version 8
#BeginDescription
in this TSL, you will be allowed to select an insertion Point.
then fill out the Part and the notes and this will insertion it into the drawing and allow you to output this information to the database.















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");

PropString sDimStyle (0,_DimStyles,T("Select the DimStyle"));
PropInt nColor (0,171,T("Set the Color"));

PropDouble dScale1 (0, U(20),T("Scale"));

if (dScale1<=0.1)
	dScale1.set(1);
//deal with the instertion point
//if (_bOnInsert){
//	showDialogOnce();
//	_Pt0 = getPoint(T("Select the Insertion Point"));	
//	return;
//}

//control the color if the designer places a stupid value
if (nColor > 255 || nColor < -1) nColor.set(171);

if (_Map.hasPoint3d("ptOrg"))
	_Pt0=_Map.getPoint3d("ptOrg");
else
{
	eraseInstance();
	return;
}
	
Map mpShape;
if (_Map.hasMap("mpShape"))
	mpShape=_Map.getMap("mpShape");
else
{
	eraseInstance();
	return;
}

if (mpShape.length()==0)
{
	eraseInstance();
	return;
}

//setting the display colour
Display disp(nColor);
disp.dimStyle(sDimStyle);
//display the Strings

String sName = mpShape.getString("Name");
String sDesc = mpShape.getString("Description");

disp.draw(sName, _Pt0, _XW, _YW, 1, 1);
disp.draw(sDesc, _Pt0+_XW*U(1200), _XW, _YW, 1, 1);

PLine plShapeOp = mpShape.getPLine("PLine");
//setToAlignCoordSys(Point3d ptOrigFrom, Vector3d vecXFrom, Vector3d vecYFrom, Vector3d vecZFrom, Point3d ptOrigTo, Vector3d vecXTo, Vector3d vecYTo, Vector3d vecZTo);

CoordSys cs;
CoordSys csPl=plShapeOp.coordSys();
//CoordSys csTransfor (_Pt0+_XW*U(3000), _XW*(1/dScale1), _YW*(1/dScale1), _ZW*(1/dScale1));
cs.setToAlignCoordSys(csPl.ptOrg(), _XW, _YW, _ZW, _Pt0+_XW*U(4500), _XW*(1/dScale1), _YW*(1/dScale1), _ZW*(1/dScale1));
plShapeOp.transformBy(cs);

disp.draw(plShapeOp);
//disp.draw("(this is only on for test)" + " " +sArPlateTagArt[nPlate],_Pt0,_XW,_YW,0,-3,_kDeviceX);
//create the compare Keys for the number sequence
setCompareKey(sName);


//Triger SHAPE TSL to EDIT
String strChangeEntity = T("Edit Shape");
addRecalcTrigger(_kContext, strChangeEntity );
if (_bOnRecalc && _kExecuteKey==strChangeEntity)
{
	//Edit this Shape
	Point3d ptInsert=getPoint("Select Insertion Point");
	String strScriptName = "Hsb_Op-Shape"; // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Element lstElements[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	TslInst tsl;
	//Map mpToClone;
	//mpToClone.setPoint3d("ptOrg", _Pt0+_YW*U(100));
	lstPropString.setLength(0);
	lstPropString.append(sName);
	lstPropString.append(sDesc);
	lstPropString.append(sDimStyle);
	
	lstPoints.append(ptInsert);
	
	//ExecutionModes for shape tsl
	//0 = Insert
	//1 = Recalc (default)
	//2 = Edit
	//3 = Delete
	//4 = ...
	mpShape.setInt("ExecutionMode",2);
	tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mpShape); // create new instance
	tsl.transformBy(ptInsert-tsl.ptOrg());
	//tsl.showDialog(); // allows the user to input the values of the newly created tsl
}


//Triger SHAPE TSL to Erase
String strEraseEntity = T("Erase Shape");
addRecalcTrigger(_kContext, strEraseEntity);
if (_bOnRecalc && _kExecuteKey==strEraseEntity)
{
	//Edit this Shape
	String strScriptName = "Hsb_Op-Shape"; // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Element lstElements[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	TslInst tsl;
	//Map mpToClone;
	//mpToClone.setPoint3d("ptOrg", _Pt0+_YW*U(100));
	lstPropString.setLength(0);
	lstPropString.append(sName);
	lstPropString.append(sDesc);
	lstPropString.append(sDimStyle);

	tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mpShape); // create new instance
	//tsl.showDialog(); // allows the user to input the values of the newly created tsl
}




/////////////////////////////////////


// collect from empty group
	Group gr;
	Entity ents[0];
	ents = gr.collectEntities(TRUE,TslInst(),_kModelSpace);
	
// check if of same type

	String sTypeMaster, sTypeSingle;
	sTypeSingle = "OPENING CATALOG";
	sTypeSingle.makeUpper();
	for (int i = 0; i < ents.length();i++)
	{
		TslInst tsl = (TslInst)ents[i];
		if (!tsl.bIsValid())
			continue;
		String sName = tsl.scriptName();
		sName.makeUpper();
		if (sName == "HSB_OP-CATALOGTABLE")
		{
			sTypeMaster = tsl.propString(1);
			sTypeMaster.makeUpper();
			Map mapTsl = tsl.map();
			if (sTypeMaster == sTypeSingle )
			{
				mapTsl = tsl.map();
				mapTsl.setEntity(_ThisInst.handle(),_ThisInst);//.handle(),
				tsl.setMap(mapTsl);
				tsl.transformBy(0 * _XW);
			}
			else if (mapTsl.hasEntity(_ThisInst.handle()))
			{
				mapTsl.removeAt(_ThisInst.handle(),FALSE);	
				tsl.setMap(mapTsl);
			}
			
		}	
	}
//////////////////////////////////////////


//_Map.setPoint3d()














#End
#BeginThumbnail



#End
