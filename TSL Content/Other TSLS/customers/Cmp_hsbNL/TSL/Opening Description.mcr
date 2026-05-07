#Version 7
#BeginDescription
v: 1.2 add x offset prop Date: 06/Jun/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 add rotation prop Date: 06/Feb/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.0 initial version  Date: 29/Jan/2007  Author: Alberto Jena (aj@hsb-cad.com)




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
Unit (1, "mm");

PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
PropInt nColor (0,130,T("Color"));
PropInt nTextH (1,5,T("Text Height"));
PropInt nOffset (2,U(250),T("Offset from Window"));
PropInt nOffsetX (3,U(0),T("Lateral Offset"));
PropInt dRotation (4,0,T("Set Rotation"));


if(_bOnInsert)
{
	showDialogOnce();
	//if (insertCycleCount()>1) { eraseInstance(); return; }
	PrEntity ssE(T("Please select Openings"),Opening());
 	if (ssE.go())
	{
 		Entity ents[0];
 		ents = ssE.set();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Opening op1 = (Opening) ents[i];
 			_Opening.append(op1);
 		 }
 	}

 	if (_Opening.length()== 0)eraseInstance();
		
	
	//Clonning TSL 
	TslInst tsl;
	String sScriptName = scriptName(); // name of the script
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[1];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
				
	lstPropString.append(sDimStyle);
	lstPropInt.append(nColor);
	lstPropInt.append(nTextH);
	lstPropInt.append(nOffset);
	lstPropInt.append(dRotation);

	for (int i=0; i<_Opening.length(); i++)
	{
		lstEnts.setLength(0);
		lstEnts.append(_Opening[i]);
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,	lstPropInt, lstPropDouble,lstPropString);
	}		
	eraseInstance();
	return;
}

for (int k=0; k<_Opening.length(); k++)
{
	Opening op= (Opening) _Opening[k];

	if (!op.bIsValid()) return;

	setDependencyOnEntity(op);

	OpeningSF opSF= (OpeningSF) op;
	OpeningLog opLog= (OpeningLog) op;
	OpeningRoof opRoof= (OpeningRoof) op;

	String strMessage;

	if (!opSF.bIsValid())
	{
		if (!opLog.bIsValid())
		{
			if (!opRoof.bIsValid())
			{
				continue;
			}
			else
			{
				strMessage=opRoof.description();
			}
		}
		else
		{
			strMessage=opLog.description();
		}
	}
	else
	{
		strMessage=opSF.descrSF();
	}

	Element el = op.element();
	if (!el.bIsValid()) continue;

	ElemText elTexts[] = el.elemTexts();//Colect data from wall
	Vector3d vX=el.vecX();
	_Pt0 = op.coordSys().ptOrg();
	
	PLine plOut = op.plShape();
	Point3d ptExt[] = plOut.vertexPoints(TRUE);
	Point3d ptCenter;
	ptCenter.setToAverage(ptExt);
	
	Vector3d vZ=-op.coordSys().vecZ();
	Point3d ptDraw=ptCenter-_ZW*op.height()*0.5+vZ*U(nOffset)+vX*U(nOffsetX);
	
	CoordSys cs3;
	cs3.setToRotation(dRotation, _ZW, ptDraw);
	//setToRotation(dRotation, Vector3d vecAxis, Point3d ptCenter);
	
		
	Vector3d vecTextZ=-op.coordSys().vecZ();
	vecTextZ.transformBy(cs3);
	Vector3d vecTextX=_ZW.crossProduct(vecTextZ);
	
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.addViewDirection(_ZW);
	dp.textHeight(nTextH);
	dp.draw( strMessage, ptDraw, vecTextX, -vecTextZ, 0,0);

	Display dp1(nColor);
	dp1.dimStyle(sDimStyle);
	dp1.addViewDirection(el.vecZ());
	dp1.textHeight(nTextH);
	dp1.draw( strMessage, ptCenter, vecTextX, _ZW, 0,0);

	assignToElementGroup(el, FALSE, 0, 'Z');
}


#End
#BeginThumbnail





#End
