#Version 7
#BeginDescription
Modify by: RH; rh@hasb-cad.com; version: 1.5 date: 2006/Jul/18
Modify by: RH; rh@hasb-cad.com; version: 1.4
Modify by: RH; rh@hasb-cad.com; version: 1.3
Modify by: RH; rh@hasb-cad.com; version: 1.2
Modify by: RH; rh@hasb-cad.com; version: 1.1


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 1
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
//Units
U(1,"mm");

//Props and Basics
String sIE[] = {T("Inside"), T("Outside")};
PropString psIE( 0, sIE, T("Side for Brace"));
//PropString psText( 1, "Window", T("Description")); 
PropInt pnColor (0, 3, T("Color"));
PropDouble pdFactor ( 0, 1, T("Scale"));
PropDouble pdDistWall ( 1, U(500), T("Distance to Wall"));
PropDouble pdOffsetX ( 2, U(0), T("Offset in X"));

if(_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	PrEntity ssE(T("Please select Element"),Element());
 	if (ssE.go())
	{
 		Entity ents[0];
 		ents = ssE.set();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Element el = (Element)ents[i];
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
				
	lstPropString.append(psIE);
	lstPropDouble.append(pdFactor);
	lstPropDouble.append(pdDistWall);
	lstPropDouble.append(pdOffsetX);
	lstPropInt.append(pnColor);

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

double dpCircleR = U(300 * pdFactor);
double dpTextVal = U(120 * pdFactor);

String arStrText[0];
Point3d ptDraw[0];

if (_Element.length()<1) return;

Element el=_Element[0];

_Pt0=el.ptOrg();

	String  Text[0]; // 2006/06/19; rh@hsb-cad.com
	Point3d ptOrigen[0];// 2006/06/19; rh@hsb-cad.com
	Element elToUse = el;
	ElemText elTexts[] = elToUse.elemTexts();
	ElemText et[0];
	et = elToUse.elemTexts();  

	for (int j = 0; j <et.length(); j++)
	{
		Point3d textorig = et[j].ptOrg();
		//et[j].ptOrg().vis();
	   
	  	String eltext = et[j].text();
	    	String textCode = et[j].code();
	    	String textSubCode = et[j].subCode();
	
	    	String Text = eltext;//+textCode+textSubCode;
		if(textCode=="WINDOW" && textSubCode == "HEADER")
		{
			arStrText.append(Text);
			ptDraw.append(textorig);
		}
	}
////////	
		Opening opAll[] = elToUse.opening();
		
		Vector3d vecElX = elToUse.vecX();
		Vector3d vecElY = elToUse.vecY();
		Vector3d vecElZ = elToUse.vecZ();
	
		Line lnPtOrg (elToUse.ptOrg(),vecElX);
		
		Beam bmHor [] = vecElY.filterBeamsPerpendicularSort(elToUse.beam());
		Beam bmVer [] = vecElX.filterBeamsPerpendicularSort(elToUse.beam());
		Beam bmSills [0];
		
		if ( psIE == "Outside") vecElZ = -elToUse.vecZ();
	
		for ( int x = 0;  x < opAll.length(); x++)
		{
		int Position=0;// 2006/06/19; rh@hsb-cad.com
		
		Vector3d vecTextX = vecElX;
		Vector3d vecTextY = vecElY;
		Vector3d vecTextZ = elToUse.vecZ();
		
		Point3d ptOpening = opAll[x].coordSys().ptOrg();
		ptOpening.vis(1);
		PLine plOpSh = opAll[x].plShape();
		Point3d ptOpStart = Line( plOpSh.ptStart(), vecElY).closestPointTo( elToUse.ptOrg());
		Point3d ptOpEnd = Line( plOpSh.ptMid(), vecElY).closestPointTo( elToUse.ptOrg());
		
		LineSeg liOpening ( ptOpStart, ptOpEnd);
		liOpening.vis(2);
		liOpening.ptMid().vis(2);
		//----------
		Point3d ptNewMid = lnPtOrg.closestPointTo(liOpening.ptMid());
		ptNewMid.vis();
		
		
		//Point3d ptDrawMid = liOpening.ptMid() + vecElZ*pdDistWall + vecElX*pdOffsetX;
		Point3d ptDrawMid = ptNewMid + vecElZ*pdDistWall + vecElX*pdOffsetX;
		//ptDrawMid.vis(6);		
		for (int k=0; k<ptDraw.length(); k++)
		{
		PLine plCircle;
		plCircle.createCircle( ptDrawMid+ vecElZ*U(50), _ZW, dpCircleR);
		dp1.draw( plCircle);
		
		//// 2006/06/19; rh@hsb-cad.com
		if (ptDraw.length()>1)
		{
			for (int m=0; m<ptDraw.length()-1; m++)
			{
				ptDraw[m].vis(2);
				for (int n=m+1; n<ptDraw.length(); n++)
				{
					ptDraw[n].vis(2);
					if(abs(elToUse.vecX().dotProduct(ptOpening-ptDraw[m]))<abs(elToUse.vecX().dotProduct(ptOpening-ptDraw[n])))
					{
						Position=m;
					}
					else
					{
						Position=n;

					}
				}
			}
		}
		else
			Position=0;
		
		//////////// 2006/06/19; rh@hsb-cad.com
		//String sText1 =Text[Position]; //  rh@hsb-cad.com
		String sText1 =arStrText[Position];
		double dText2 = 0;
		//double dText2 = opAll[x].sillHeight();
		//double dText2 = opAll[x].headHeight();
		//double dText3 = opAll[x].sillHeight();
		double dText3 = 0;
		
		//Lenght of Sill or Door
		double dText4 =0;	
		int a = opAll[x].openingType();
		if (opAll[x].openingType()==_kWindow || opAll[x].openingType()==_kOpening)
		{
			PLine plaux (opAll[x].plShape());
			PlaneProfile ppAux (plaux);
			ppAux.shrink(-U(25));
			PLine plOpAux [] = ppAux.allRings();
			Body bdaux (plOpAux[0],vecElZ*U(50),1);
			bdaux.vis(1);
			Beam bmSill [] = bdaux.filterGenBeamsIntersect(bmHor);
			Beam bmSillFin;
			
			for(int i =0;i<bmSill.length();i++)
			{
				if(bmSill[i].type()==_kSill  )
				{
					bmSillFin=bmSill[i];
					double dSillW = bmSillFin.dD(vecElY);
					dText4 = bmSillFin.dL();//lenght of Sill
					//------
					dText2 = abs(vecElY.dotProduct((bmSillFin.ptCen()+vecElY*dSillW*.5) -ptNewMid));
				}
				if(bmSill[i].type()==_kHeader || bmSill[i].type()==_kSFTransom )
				{
					double ddist = abs(vecElY.dotProduct(elToUse.ptOrg()-bmSill[i].ptCen()))-bmSill[i].dD(vecElY)*.5;
					dText3=ddist;//Height of window with gap
				}

			}		
		}
		if(opAll[x].openingType()==_kDoor)
		{
			PLine plaux (opAll[x].plShape());
			PlaneProfile ppAux (plaux);
			ppAux.shrink(-U(25));
			PLine plOpAux [] = ppAux.allRings();
			Body bdaux (plOpAux[0],vecElZ*U(50),1);
			bdaux.vis(1);
			Beam bmDoor [] = bdaux.filterGenBeamsIntersect(bmVer);
			double ddist = abs(vecElX.dotProduct(bmDoor [1].ptCen()-bmDoor [0].ptCen()))-bmDoor [0].dD(vecElX);
			dText4 = ddist; //Width of door with the gap
			Beam bmDoorHead [] = bdaux.filterGenBeamsIntersect(bmHor);
			for(int i =0;i<bmDoorHead.length();i++)
			{
				if(bmDoorHead[i].type()==_kHeader  )
				{
					double d = bmDoorHead[i].dD(vecElY);
					double ddist = abs(vecElY.dotProduct(elToUse.ptOrg()-bmDoorHead[i].ptCen()))-bmDoorHead[i].dD(vecElY)*.5;
					dText3=ddist; //Height of door with the gap
				}
			}
		}
	
		dp1.draw( sText1, ptDrawMid, vecTextX, -vecTextZ, 0,0);
		dp1.draw( dText3, ptDrawMid - vecTextZ*dpTextVal, vecTextX, -vecTextZ, 0,0);
		dp1.draw( dText2, ptDrawMid + vecTextZ*dpTextVal, vecTextX, -vecTextZ, 0,0);
		dp1.draw( dText4, ptDrawMid + vecTextZ*dpTextVal*2, vecTextX, -vecTextZ, 0,0);
		
		Point3d ptLine1 = ptDrawMid - vecElX*dpTextVal - vecElZ*(dpTextVal/2);
		Point3d ptLine2 = ptDrawMid + vecElX*dpTextVal - vecElZ*(dpTextVal/2);
		PLine plText1 ( ptLine1, ptLine2);

		Point3d ptLine3 = ptDrawMid - vecElX*dpTextVal + vecElZ*(dpTextVal/2);
		Point3d ptLine4 = ptDrawMid + vecElX*dpTextVal + vecElZ*(dpTextVal/2);
		PLine plText2 ( ptLine3, ptLine4);
		
		Point3d ptLine5 = ptDrawMid - vecElX*dpTextVal + vecElZ*(dpTextVal*1.5);
		Point3d ptLine6 = ptDrawMid + vecElX*dpTextVal + vecElZ*(dpTextVal*1.5);
		PLine plText3 ( ptLine5, ptLine6);
		
		dp1.draw ( plText1);
		dp1.draw ( plText2);
		dp1.draw ( plText3);

		}//end for k
	}//end for x
	assignToElementGroup( elToUse, FALSE, 0, 'T');




#End
#BeginThumbnail



#End
