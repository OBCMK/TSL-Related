#Version 7
#BeginDescription
Author: Santiago Ramírez (sr@hsb-cad.com)
v:1.2: 
comments :   Beam with Name Code "A" needs to be HeadBinder;
                     Beam with Name Code "B" needs to be Top Plate;
                     Beam with Name Code "C" needs to be Bottom Plate;


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// basics and props
U(1,"mm");
	
String strStudOptions[]={T("House"),T("Drill")};
PropString prStrStudOp(0,strStudOptions,T("Stud Options"));
	
PropDouble dHeigthStud(0,U(1000),T("Stud Heigth"));
// house
PropDouble dWidth(1,U(30),T("House Width"));
PropDouble dLength(2,U(100),T("House Length"));

//drill
PropDouble dDiam(3,U(15),T("Drill Diameter"));


	
PropString sDimStyle(1,_DimStyles,T("Dimstyle"));
PropInt nColor (0,171,T("Color"));
String strError=T("House Length greater than Pipe Guard");
String strErrorDrill=T("Drill grater that Beam Width");
String strErrorHouse=T("House depth greater than Beam Width");

//Point3d ptReference;
	
			
//Dril? House?
int nPipeOp=strStudOptions.find(prStrStudOp);


// bOnInsert   
if(_bOnInsert){
	showDialog();
	PrEntity ssE(T("Select a set of beams"),Beam());
	if( ssE.go() ) {
	_Beam = ssE.beamSet();
	}

	
	TslInst tsl;
	String sScriptName= "StudPipeGuard"; // name of the script;
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[0];
	Beam lstBeams[1];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	//Parameters for clone tsl		
	lstPropInt.setLength(0);
	lstPropString.setLength(0) ;
	lstPropDouble.setLength(0) ;		

	lstPropString.append(prStrStudOp);
	lstPropString.append(sDimStyle);
	lstPropDouble.append(dHeigthStud);
	lstPropDouble.append(dWidth);
	lstPropDouble.append(dLength);
	lstPropDouble.append(dDiam);
	lstPropInt.append (nColor);			


	for(int i=0;i<_Beam.length();i++)
	{
		Beam Bm=_Beam[i];	
		lstBeams.setLength(0);
		lstBeams.append(Bm);
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
	
	}
	eraseInstance();
	return;
}


//one wall unless
if(_Beam.length()<1)
	return;
//

CoordSys cs[0];
Vector3d vx[0], vy[0], vz[0];
Point3d ptOrg[0];
Beam bmC[0];
double dC=0;
	
for (int i=0; i<_Beam.length(); i++)
{
	cs.append(_Beam[i].element().coordSys());
	vx.append(_Beam[i].element().coordSys().vecX());	
	vy.append(_Beam[i].element().coordSys().vecY());
	vz.append(_Beam[i].element().coordSys().vecZ());	
	ptOrg.append(_Beam[i].element().coordSys().ptOrg());		
}

Element arElem[0];
for(int i=0;i<_Beam.length();i++)
	arElem.append(_Beam[i].element());
	
for(int i=0;i<arElem.length();i++)
{
	bmC.append(arElem[i].beam());
	if(bmC.length()>0)
	{
		for(int j=0;j<bmC.length();j++)
		{
			//obtain the beam code "C" Bottom plate
			String sBmCode=bmC[j].name("beamcode").token(0);
			sBmCode.makeUpper();
			if(sBmCode=="C")
			{
				dC=bmC[j].dD(arElem[i].vecY());
			}
		}
	}
}
				
				
	
if(arElem.length()>0)
{
	
	for (int i=0;i<_Beam.length();i++)
	{	
		Vector3d vecaux(arElem[i].vecX()+ arElem[i].vecZ());
		vecaux.normalize();
		Vector3d vecaux1(-arElem[i].vecX()+ arElem[i].vecZ());
		vecaux1.normalize();
				
		double dBmLen=_Beam[i].dL();
		double dBmWidth=_Beam[i].dD(arElem[i].vecZ());
		double dBmHeigth=_Beam[i].dD(arElem[i].vecX());
		
		Point3d ptCentBott=_Beam[i].ptCen()- arElem[i].vecY()*(dBmLen*.5)- arElem[i].vecY()*dC ;
		//ptCentBott.vis(3);
		//_Pt0=_Beam[i].ptCen();
		
		//arElem[i].vecX().vis(ptCentBott,0);
		//arElem[i].vecY().vis(ptCentBott,1);
		//arElem[i].vecZ().vis(ptCentBott,2);
			
		//house
		if(nPipeOp==0)
		{
			Point3d ptHouse=ptCentBott-arElem[i].vecZ()*(dBmWidth*.5)+arElem[i].vecY()*dHeigthStud  ;
			_Pt0=ptHouse;
			
			if(dWidth<(dBmWidth/4))
			{
				if(dWidth>dBmWidth)
				{
					reportMessage(strErrorHouse);
					eraseInstance();
					return;
				}
				
				House hs(ptHouse,arElem[i].vecX(),arElem[i].vecY(),arElem[i].vecZ(),dBmHeigth*2,dLength,dWidth,0,0,1,   0,_kNotRound);
				_Beam[i].addTool(hs); 
				
				//Display something
				double dSize = Unit(25, "mm");
				Point3d ptDraw = _Pt0;
				Display dspl (-1);
				PLine pl1(_ZW);
				PLine pl2(_ZW);
				pl1.addVertex(ptDraw+vecaux*dSize);
				pl1.addVertex(ptDraw-vecaux*dSize);
				pl2.addVertex(ptDraw-vecaux1*dSize);
				pl2.addVertex(ptDraw+vecaux1*dSize);
				dspl.draw(pl1);
				dspl.draw(pl2);
			}
			if(dWidth>=(dBmWidth/4))
			{
				if(dLength>U(160))
				{
					reportMessage(strError);
					eraseInstance();
					return;
				}
				
				if(dWidth>dBmWidth)
				{
					reportMessage(strErrorHouse);
					eraseInstance();
					return;
				}

				House hs(ptHouse,arElem[i].vecX(),arElem[i].vecY(),arElem[i].vecZ(),dBmHeigth*2,dLength,dWidth ,0,0,1,   0,_kNotRound);
				_Beam[i].addTool(hs); 
							
				//Calculate  poliline metal part
				PLine plPG(-arElem[i].vecX());
				_Pt0=ptHouse;
				
				Point3d ptUp=ptHouse+arElem[i].vecY()*(U(160*.5));
				Point3d ptTop1=ptUp+arElem[i].vecX()*(U(40*.5));
				Point3d ptTop2=ptUp-arElem[i].vecX()*(U(40*.5));
				Point3d ptBott1=ptTop1-arElem[i].vecY()*(U(160));
				Point3d ptBott2=ptTop2-arElem[i].vecY()*(U(160));
							
				plPG.addVertex(ptTop1);
				plPG.addVertex(ptBott1);
				plPG.addVertex(ptBott2);
				plPG.addVertex(ptTop2);
							
				Body dbPG(plPG,-arElem[i].vecZ()*U(1.2));
								
				Display disp(9);
				disp.draw(dbPG);
				
				//Hardware
				Hardware hPG("Pipe Guard", " " ,"P.G.",0,0,1,",");
				//Nails
				Hardware hNails("Nails", " " ,"ZN65",0,0,4,",");	
			}
		}
		
		if(nPipeOp==1)
		{
			Point3d ptDrill=ptCentBott+arElem[i].vecY()*dHeigthStud-arElem[i].vecX()*(dBmHeigth*.5)  ;
			//ptDrill.vis(3);
			_Pt0=ptDrill+arElem[i].vecX()*(dBmHeigth*.5);

			
			if(dDiam<(dBmWidth/4))
			{
				if(dDiam>dBmWidth)
				{
					reportMessage(strErrorDrill);
					eraseInstance();
					return;
				}

				Drill dllStud (ptDrill,arElem[i].vecX(),dBmHeigth*2,(dDiam*.5) );
				dllStud .addMeToGenBeams(_Beam);
				
				//Display something
				double dSize = Unit(25, "mm");
				Point3d ptDraw = _Pt0;
				Display dspl (-1);
				PLine pl1(_ZW);
				PLine pl2(_ZW);
					pl1.addVertex(ptDraw+vecaux*dSize);
				pl1.addVertex(ptDraw-vecaux*dSize);
				pl2.addVertex(ptDraw-vecaux1*dSize);
				pl2.addVertex(ptDraw+vecaux1*dSize);

				dspl.draw(pl1);
				dspl.draw(pl2);
			}
			
			if(dDiam>=(dBmWidth/4))
			{
				if(dDiam>dBmWidth)
				{
					reportMessage(strErrorDrill);
					//eraseInstance();
					return;
				}
				
				
				Drill dllStud (ptDrill,arElem[i].vecX(),dBmHeigth*2,(dDiam*.5) );
				dllStud .addMeToGenBeams(_Beam);
				
				Point3d ptPG=ptDrill+arElem[i].vecX()*(dBmHeigth*.5)-arElem[i].vecZ()*(dBmWidth*.5);
				
				//Calculate  poliline metal part
				PLine plPG(-arElem[i].vecX());
				Point3d ptUp=ptPG+arElem[i].vecY()*(U(160*.5));
				Point3d ptTop1=ptUp+arElem[i].vecX()*(U(40*.5));
				Point3d ptTop2=ptUp-arElem[i].vecX()*(U(40*.5));
				Point3d ptBott1=ptTop1-arElem[i].vecY()*(U(160));
				Point3d ptBott2=ptTop2-arElem[i].vecY()*(U(160));
			
				plPG.addVertex(ptTop1);
				plPG.addVertex(ptBott1);
				plPG.addVertex(ptBott2);
				plPG.addVertex(ptTop2);
							
				Body dbPG(plPG,-arElem[i].vecZ()*U(1.2));
								
				Display disp(9);
				disp.draw(dbPG);
				
				//Hardware
				Hardware hPG("Pipe Guard", " " ,"P.G.",0,0,1,",");
				//Nails
				Hardware hNails("Nails", " " ,"ZN65",0,0,4,",");	
			}
		}
	}
}
	


#End
#BeginThumbnail

#End
