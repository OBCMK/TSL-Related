#Version 7
#BeginDescription
v1.2: 14/Feb/2007: Roberto Hallo (rh@hsb-cad.com)
- bIsvalid Elements
v1.1: 05/Jan/2007: Roberto Hallo (rh@hsb-cad.com)
- Walls elevation

v1.0: 03/Jan/2007: Roberto Hallo (rh@hsb-cad.com)

*************************************************************************
 COPYRIGHT
 ---------
 Copyright (C) 2006 by
 hsbSOFT N.V.
 ECUADOR

 The program may be used and/or copied only with the written
 permission from hsbSOFT N.V., or in accordance with
 the terms and conditions stipulated in the agreement/contract
 under which the program has been supplied.
 All rights reserved.
*************************************************************************


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 1
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
//Units
U(1,"mm");

//Props and Basics
String sIE[] = {T("Inside"), T("Outside")};
PropString psIE( 0, sIE, T("Side for Brace"));
PropInt pnColor (0, 3, T("Color"));
PropDouble pdFactor ( 0, 1, T("Scale"));
PropDouble pdDistWall ( 1, U(500), T("Distance to Wall"));
PropDouble pdOffsetX ( 2, U(0), T("Offset in X"));

double dTolerance=U(50);
if(_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	PrEntity ssE(T("Please select Element that don't have Openings"),Element());
 	if (ssE.go())
	{
 		Entity ents[0];
 		ents = ssE.set();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Element el = (Element)ents[i];
			if(!el.bIsValid())
			{
				continue;
			}
				if(el.opening().length()==0 && (el.ptOrg().Z()-dTolerance)>0)//Control which wall is valid
					_Element.append(el);
 		 }
	
 	if (ents.length()== 0)eraseInstance();
 	}
	showDialog();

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
				
	lstPropString.append(psIE);//Side of display
	lstPropDouble.append(pdFactor);//Scale Factor
	lstPropDouble.append(pdDistWall);//Distance form wall
	lstPropDouble.append(pdOffsetX);//Horizontal offset
	lstPropInt.append(pnColor);//Display color

	for (int i=0; i<_Element.length(); i++)
	{
		lstEnts.setLength(0);
		lstEnts.append(_Element[i]);
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,	lstPropInt, lstPropDouble,lstPropString);
	}		
eraseInstance();
	
}//end of bOninsert

	Display dp1( pnColor);
	dp1.textHeight( U(70 * pdFactor));

	double dpCircleR = U(300 * pdFactor);//Circle Radio
	double dpTextVal = U(120 * pdFactor);//Text Height
	
	//Points to display the data
	String StrTextCode;
	Point3d ptDraw;//Draw Point

	if (_Element.length()<1) return;

	Element el=_Element[0];

	_Pt0=el.ptOrg();
	
	//Distance from floor
	double dDistFromFloor = el.ptOrg().Z();
	double dElevation = el.dFloorGroupHeight();
	dDistFromFloor = dDistFromFloor - dElevation;//Total elevation from each floor
	
	//Elemet Text form Wall
	String  Text[0]; 
	Point3d ptOrigen[0];
	ElemText elTexts[] = el.elemTexts();
	ElemText et[0];
	et = el.elemTexts();  

	for (int j = 0; j <et.length(); j++)
	{
		Point3d textorig = et[j].ptOrg();
		et[j].ptOrg().vis(1);
	   
	  	String eltext = et[j].text();
	    	String textCode = et[j].code();
	    	String textSubCode = et[j].subCode();
	
	    	String Text = eltext;//+textCode+textSubCode;
		if(textCode=="DETAIL" && textSubCode == "1")
		{
			StrTextCode = Text;
			ptDraw = textorig;
		}
	}
	
	ptDraw.vis(3);
	
	//Cordiante system of Wall
	Vector3d vecElX = el.vecX();
	Vector3d vecElY = el.vecY();
	Vector3d vecElZ = el.vecZ();
		
	if ( psIE == "Outside") 	vecElZ = -el.vecZ();
	
	//Point to draw
	Point3d ptToDraw = ptDraw + vecElZ *U(pdDistWall) - vecElY *U(dDistFromFloor) + vecElX*pdOffsetX ;
	
	//Text Vectors	
	Vector3d vecTextX = vecElX;
	Vector3d vecTextY = vecElY;
	Vector3d vecTextZ = el.vecZ();
	
	//Display Circle
	PLine plCircle;
	if(psIE != "Outside")
		plCircle.createCircle( ptToDraw+ vecElZ*U(50), _ZW, dpCircleR);
	else
		plCircle.createCircle( ptToDraw- vecElZ*U(50)*pdFactor , _ZW, dpCircleR);
		
	dp1.draw( plCircle);

	//Doubles that will almacenate the width of wall
	double dWidth = 0;//Wall width
	double dText4 = 0;
	
	PLine plWall = el.plOutlineWall();
	Body bdWall (plWall, vecElY *U(100));
	Point3d ptLeft [] = bdWall.extremeVertices(vecElX );
	Point3d ptRigth [] = bdWall.extremeVertices(-vecElX );
	dWidth = abs(vecElX.dotProduct(ptLeft [0]- ptRigth [0]));
	bdWall.vis(1);
	
	dp1.draw( StrTextCode , ptToDraw, vecTextX, -vecTextZ, 0,0);
	dp1.draw( dDistFromFloor , ptToDraw- vecTextZ*dpTextVal, vecTextX, -vecTextZ, 0,0);
	dp1.draw( dText4 , ptToDraw+ vecTextZ*dpTextVal, vecTextX, -vecTextZ, 0,0);
	dp1.draw( dWidth, ptToDraw+ vecTextZ*dpTextVal*2, vecTextX, -vecTextZ, 0,0);
		
	//Display control
	if(psIE == "Outside")
			ptToDraw = ptToDraw -  vecElZ*U(100)*pdFactor ;
	
	Point3d ptLine1 = ptToDraw- vecElX*dpTextVal - vecElZ*(dpTextVal/2);
	Point3d ptLine2 = ptToDraw+ vecElX*dpTextVal - vecElZ*(dpTextVal/2);
	PLine plText1 ( ptLine1, ptLine2);

	Point3d ptLine3 = ptToDraw- vecElX*dpTextVal + vecElZ*(dpTextVal/2);
	Point3d ptLine4 = ptToDraw+ vecElX*dpTextVal + vecElZ*(dpTextVal/2);
	PLine plText2 ( ptLine3, ptLine4);
		
	Point3d ptLine5 = ptToDraw- vecElX*dpTextVal + vecElZ*(dpTextVal*1.5);
	Point3d ptLine6 = ptToDraw+ vecElX*dpTextVal + vecElZ*(dpTextVal*1.5);
	PLine plText3 ( ptLine5, ptLine6);
		
	dp1.draw ( plText1);
	dp1.draw ( plText2);
	dp1.draw ( plText3);
	
	assignToElementGroup( el, FALSE, 0, 'T');


#End
#BeginThumbnail



#End
