#Version 7
#BeginDescription
Modify by: RH (ElemenText Fixed; rh@hasb-cad.com; version: 2.5; date: 2007/Mar/06
Modify by: RH (OpeningSF added); rh@hasb-cad.com; version: 2.4; date: 2007/Jan/30
Modify by: RH (OpeningSF added); rh@hasb-cad.com; version: 2.3; date: 2007/Jan/26
Modify by: RH (Window Detail code Description); rh@hasb-cad.com; version: 2.2; date: 2007/Jan/22
Modify by: RH (Codes of ElemTexts); rh@hasb-cad.com; version: 2.1 date: 2007/Jan/19
Modify by: RH; rh@hasb-cad.com; version: 2.0 date: 2007/Jan/17
Modify by: RH; rh@hasb-cad.com; version: 1.52 date: 2006/Oct/03
Modify by: RH; rh@hasb-cad.com; version: 1.51 date: 2006/Aug/31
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
#MajorVersion 2
#MinorVersion 5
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
				
	lstPropString.append(psIE);//Side of the description
	lstPropDouble.append(pdFactor);//Scale Factor
	lstPropDouble.append(pdDistWall);//Distance from wall
	lstPropDouble.append(pdOffsetX);//Horizontal Offset
	lstPropInt.append(pnColor);//Display Color

	for (int i=0; i<_Element.length(); i++)
	{
		lstEnts.setLength(0);
		lstEnts.append(_Element[i]);
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,	lstPropInt, lstPropDouble,lstPropString);
	}		
	eraseInstance();
	
}//end of bOninsert

//-------------------------
	Display dp1( pnColor);
	dp1.textHeight( U(70 * pdFactor));

	double dpCircleR = U(300 * pdFactor);//Circle Radius
	double dpTextVal = U(120 * pdFactor);//Text height

	String arStrText[0];//element code
	Point3d ptDraw[0];//Draw point

	if (_Element.length()<1) return;
	
	Element elToUse = _Element[0];
	_Pt0=elToUse.ptOrg();

	String  Text[0]; // 2006/06/19; rh@hsb-cad.com
	Point3d ptOrigen[0];// 2006/06/19; rh@hsb-cad.com
	
	ElemText et[0];
	et = elToUse.elemTexts();  //Colect data from wall
	int ncont= 0;
	
	for (int j = 0; j <et.length(); j++)
	{
		Point3d textorig = et[j].ptOrg();
			   
	  	String eltext = et[j].text();
	    	String textCode = et[j].code();//Code of Element 
	    	String textSubCode = et[j].subCode();
	
	    	String Text = eltext;//+textCode+textSubCode;
		
		if(textCode=="WINDOW" && textSubCode == "HEADER")
		{
			arStrText.append(Text);
			ptDraw.append(textorig);
			ncont++;
			//textorig.vis(2);
		}//end if
			
	}//next j
	
	Opening opAll[] = elToUse.opening();//Collect all openings of walls
	//Asign element vectors
	Vector3d vecElX = elToUse.vecX();
	Vector3d vecElY = elToUse.vecY();
	Vector3d vecElZ = elToUse.vecZ();
	
	//---------------------------2007/01/26
	for(int k = 0; k <opAll.length(); k++)
	{
		int Flag=TRUE;
		
		for(int l =0; l < ptDraw.length(); l++)
		{
			//ptDraw[l].vis(3);
			if(abs(vecElX .dotProduct(opAll[k].coordSys().ptOrg()- ptDraw[l])) < U(80))
			{
				Flag=FALSE;
			}//end if
		}//next l 
		
		if (Flag)
		{
			OpeningSF openSF = (OpeningSF)opAll[k];
			
			if (openSF.bIsValid()) 
			{
				arStrText.append(openSF.descrPlate());
				ptDraw.append(opAll[k].coordSys().ptOrg());
			}//end if
		}//end if
	}//next k


	for (int k=0; k<ptDraw.length(); k++)
	{
		ptDraw[k].vis(3);
		
	}


	if(arStrText.length()<1)
	{
		eraseInstance();
		return;
	}
				
	Line lnPtOrg (elToUse.ptOrg(),vecElX);
		
	//Beams sorted
	Beam bmHor [] = vecElY.filterBeamsPerpendicularSort(elToUse.beam());
	Beam bmVer [] = vecElX.filterBeamsPerpendicularSort(elToUse.beam());
		
	if(bmHor.length() <1 || bmVer.length() < 1 )
	{
		reportMessage("\n"+T("The wall must be generated first"));
		return;
		eraseInstance();
	}
		
	Beam bmSills [0];
		
	if ( psIE == "Outside") vecElZ = -elToUse.vecZ();
	
	for ( int x = 0;  x < opAll.length(); x++)
	{
		int Position=0;// 2006/06/19; rh@hsb-cad.com
	
		//Vectors for text
		Vector3d vecTextX = vecElX;
		Vector3d vecTextY = vecElY;
		Vector3d vecTextZ = elToUse.vecZ();
	
		Point3d ptOpening = opAll[x].coordSys().ptOrg();
		PLine plOpSh = opAll[x].plShape();
		Point3d ptOpStart = Line( plOpSh.ptStart(), vecElY).closestPointTo( elToUse.ptOrg());
		Point3d ptOpEnd = Line( plOpSh.ptMid(), vecElY).closestPointTo( elToUse.ptOrg());
		
		LineSeg liOpening ( ptOpStart, ptOpEnd);
		liOpening.vis(2);
		//liOpening.ptMid().vis(2);
		//----------
		Point3d ptNewMid = lnPtOrg.closestPointTo(liOpening.ptMid());
		//ptNewMid.vis();
		
		Point3d ptDrawMid;
		ptDrawMid = ptNewMid + vecElZ*pdDistWall + vecElX*pdOffsetX;
	
		//ptDrawMid.vis(6);		
		//for (int k=0; k<ptDraw.length(); k++)
		//{
		PLine plCircle;
			if(psIE != "Outside")
				plCircle.createCircle( ptDrawMid+ vecElZ*U(50)*pdFactor, _ZW, dpCircleR);
			else
				plCircle.createCircle( ptDrawMid - vecElZ*U(50)*pdFactor , _ZW, dpCircleR);
							
			dp1.draw( plCircle);
				
			//int Position=0;// 2006/01/30; rh@hsb-cad.com					
			
			if (ptDraw.length()>1)
			{
				double dDist=1000000;
				//ptDraw[m].vis(2);
				for (int n=0; n<ptDraw.length(); n++)
				{
					//ptDraw[n].vis(3);
					if(dDist>abs(elToUse.vecX().dotProduct(ptOpening-ptDraw[n])))
					{
						dDist=abs(elToUse.vecX().dotProduct(ptOpening-ptDraw[n]));
						Position=n;
					}
				}//next n
				
				String sText1 =arStrText[Position];//Element code
				//Display the Wall detail code
				dp1.draw( sText1, ptDrawMid, vecTextX, -vecTextZ, 0,0);//Wall Detail
			}
			else
			{
				Position=0;
				String sText1 =arStrText[Position];//Element code
				//Display the Wall detail code
				dp1.draw( sText1, ptDrawMid, vecTextX, -vecTextZ, 0,0);//Wall Detail
			}

			
			String sText1 =arStrText[Position];//Element code
			double dText2 = 0;
			double dText3 = 0;
		
			//Lenght of Sill or Door
			double dText4 =0;	
					
			//If the opening is a window
			if (opAll[x].openingType()==_kWindow || opAll[x].openingType()==_kOpening)
			{
				PLine plaux (opAll[x].plShape());
				PlaneProfile ppAux (plaux);
				ppAux.shrink(-U(25));
				PLine plOpAux [] = ppAux.allRings();
				//Body bdaux (plOpAux[0],vecElZ*U(50),1);  
				Body bdaux (plOpAux[0],-vecElZ*U(25),1); //2006-10-03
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
					}//end if
				
					if(bmSill[i].type()==_kHeader || bmSill[i].type()==_kSFTransom || bmSill[i].type()==_kSFTopPlate )//2007/01/19
					{
						double ddist = abs(vecElY.dotProduct(elToUse.ptOrg()-bmSill[i].ptCen()))-bmSill[i].dD(vecElY)*.5;
						dText3=ddist;//Height of window with gap
					}//end if
				}//next i
			
				if(!bmSillFin.bIsValid())
					{
						PLine plaux (opAll[x].plShape());
						PlaneProfile ppAux (plaux);
						ppAux.shrink(-U(25));
						PLine plOpAux [] = ppAux.allRings();
						Body bdaux (plOpAux[0],-vecElZ*U(25),1);
						bdaux.vis(1);
						Beam bmDoor [] = bdaux.filterGenBeamsIntersect(bmVer);
			
						double ddist = abs(vecElX.dotProduct(bmDoor [1].ptCen()-bmDoor [0].ptCen()))-bmDoor [0].dD(vecElX);
						dText4 = ddist; //Width of door with the gap
					}//end if --> 2006-10-03		
			}//end if
	
			//If the opening is a door
			if(opAll[x].openingType()==_kDoor)
			{
				PLine plaux (opAll[x].plShape());
				PlaneProfile ppAux (plaux);
				ppAux.shrink(-U(25));
				PLine plOpAux [] = ppAux.allRings();
				Body bdaux (plOpAux[0],-vecElZ*U(25),1);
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
					}//end if
				}//next i
			}//end if
	
			//dp1.draw( sText1, ptDrawMid, vecTextX, -vecTextZ, 0,0);//Wall Detail
			dp1.draw( dText3, ptDrawMid - vecTextZ*dpTextVal, vecTextX, -vecTextZ, 0,0);//Height of window with gap
			dp1.draw( dText2, ptDrawMid + vecTextZ*dpTextVal, vecTextX, -vecTextZ, 0,0);//Hegth of sill from floor
			dp1.draw( dText4, ptDrawMid + vecTextZ*dpTextVal*2, vecTextX, -vecTextZ, 0,0);//Width of door with the gap
			
			//Control position of display		
			if(psIE == "Outside")
				ptDrawMid = ptDrawMid -  vecElZ*U(100)*pdFactor ;
		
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

			//}//next k
		}//next x
		
	assignToElementGroup( elToUse, FALSE, 0, 'T');









#End
#BeginThumbnail








#End
