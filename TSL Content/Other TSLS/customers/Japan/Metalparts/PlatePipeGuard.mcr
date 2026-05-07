#Version 7
#BeginDescription
Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(7/Dec/2006) 
version 1.4 
Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(19/Jul/2006) 
version 1.3 

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(17/Jul/2006) 
version 1.2 

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(16/Jul/2006) 
version 1.1 

v:1.0: initial version (15/Jul/2006) 
Author: Santiago Ramírez (sr@hsb-cad.com)




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents

// basics and props
U(1,"mm");
	
String strSelection[]={T("Head Binder & Top Plate"), T("Bottom Plate"),T("All")};
PropString prStrSel(1,strSelection, T("Options"));
	
String strPipeOptions[]={T("House"),T("Drill")};
PropString prStrPipOp(2,strPipeOptions,T("Pipe Options"));
	
// house
PropDouble dWidth(0,U(20),T("House Width"));
PropDouble dLength(1,U(100),T("House Length"));

//drill
PropDouble dDiam(3,U(1),T("Drill Diameter"));


	
PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
PropInt nColor (0,171,T("Color"));
Point3d ptReference;
	
//   HB & TPl  ||    BP  ||   ALL  ?
//metalparts quantity
int nNumMet=0;

int nOption=strSelection.find(prStrSel);
if(nOption==0)
	nNumMet=2;
if(nOption==1)
	nNumMet=1;
if(nOption==2)
	nNumMet=3;

			
//Dril? House?
int nPipeOp=strPipeOptions.find(prStrPipOp);
String  strError=T("House length greater than metal part");
String  strErrorWidth=T("House width greater than Beam");


// bOnInsert   
if(_bOnInsert){
	
	_Element.append(getElement(T("Select an Element")));
	_Pt0=getPoint("Select reference Point");
	showDialog();
	return;
}

if(_Map.hasEntity("bmBeam1"))
{
	Entity ent=_Map.getEntity("bmBeam1");
	ent.dbErase();
}
if(_Map.hasEntity("bmBeam2"))
{
	Entity ent=_Map.getEntity("bmBeam2");
	ent.dbErase();
}
_Map = Map();


//one wall unless
if(_Element.length()<1)
	return;
//

Element el[0];
	
if(_Element[0].bIsKindOf(Wall()))
{
	el.append(_Element[0]); 
}

CoordSys cs[0];
Vector3d vx[0], vy[0], vz[0];
Point3d ptOrg[0];
	
for (int i=0; i<el.length(); i++)
{
	cs.append(el[i].coordSys());
	vx.append(el[i].coordSys().vecX());	
	vy.append(el[i].coordSys().vecY());
	vz.append(el[i].coordSys().vecZ());	
	ptOrg.append(el[i].coordSys().ptOrg());			
}


//collect wall beams 
Beam bm[0];
Beam bmHeadBinder[0];
Beam bmTopPlate[0];
Beam bmBottomPlate[0];
bm = el[0].beam();

Vector3d vecaux(vx[0]+ vz[0]);
vecaux.normalize();
Vector3d vecaux1(-vx[0]+vz[0]);
vecaux1.normalize();

//obtain kind of beams
if(bm .length()>0)
{
	for(int i=0; i<bm.length();i++)
	{
		String sBmCode=bm[i].name("beamcode").token(0);
		sBmCode.makeUpper();
					
		if(sBmCode=="A")
		bmHeadBinder.append(bm[i]);	//HB
			 
		if(sBmCode=="B")
		bmTopPlate.append(bm[i]);	     //TP
		
		if(sBmCode=="C")
		bmBottomPlate.append(bm[i]);	//BP
	}
}

if(bmHeadBinder.length()>0)
{
	// top point
	double dHBMHeadBin=bmHeadBinder[0].dD(vy[0]);
	Point3d ptTopHB=bmHeadBinder[0].ptCen()+vy[0]*(dHBMHeadBin*.5);
		
	Line LnHBPtCen(ptTopHB,vx[0]);
	//LnHBPtCen.vis(3);
	Point3d ptIns=LnHBPtCen.closestPointTo(_Pt0);
	_Pt0=ptIns;

	//	vx[0].vis(_Pt0,1);
	//	vy[0].vis(_Pt0,2);
	//	vz[0].vis(_Pt0,3);	
}

int nVal=0;
Point3d ptHouse;
Point3d ptMetPartHB;
Point3d ptMetPartTP;
Point3d ptMetPartBP;

///////////////////////////////////HB/////////////////////
//body HB
if(bmHeadBinder.length()>0)
{
	//HB Width
	double dWthHB=bmHeadBinder[0].dD(vz[0]);
	//HB heigth
	double dHthHB=bmHeadBinder[0].dD(vy[0]);
	
	Beam bmHB[0];
	if(   nOption==0  ||   nOption==2   )
	{
		for(int i=0; i<bmHeadBinder.length(); i++)
		{
			bmHB.append(bmHeadBinder[i]);
			
			if(bmHB.length()>0)
			{
				for(int j=0;j<bmHB.length();j++)
				{
					if(nPipeOp==0)
					{
						Line lnHouse(_Pt0-vz[0]*(dWthHB*.5),vx[0]);
						ptHouse =lnHouse.closestPointTo(_Pt0);
						Line lnPtHoY(ptHouse,vy[0]);
						Plane plHB(bmHB[j].ptCen(),vy[0]);
						ptMetPartHB=(lnPtHoY.intersect(plHB,U(0)));
				//		ptMetPartHB.vis(2);
						//ptHouse .vis(3);	
						
						//////////HOUSE/////////////////////
						
				
						if(dWidth>=dWthHB)
						{
							reportMessage(strErrorWidth);    
							eraseInstance();
							return;
						}
						
						
						if(  dWidth<   (dWthHB *.5)  )
						{
							House hsHB(ptHouse, vx[0],-vy[0],vz[0],dLength,dHthHB, dWidth,0,1,1,   0,_kNotRound);
							bmHB[j].addTool(hsHB); 
							
							
							//Display something
							double dSize = Unit(25, "mm");
							Point3d ptDraw = _Pt0+vx[0]*U(0);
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
						
						if(  dWidth>=  (dWthHB *.5)  )
						{
							if(dLength>U(450))
							{
								reportMessage(strError);
								eraseInstance();
								return;
							}
							
													
							House hsHB(ptHouse, vx[0],-vy[0],vz[0],dLength,dHthHB, dWidth,0,1,1,   0,_kNotRound);
							bmHB[j].addTool(hsHB); 
							
							//Calculate  poliline metal part
							PLine plS45(-vz[0]);
							
							Point3d pTCenUp=ptMetPartHB+vy[0]*(U(25)/2);
							Point3d ptTopCor1=pTCenUp-vx[0]*(U(450)/2);
							Point3d ptBottCor1=ptTopCor1-vy[0]*U(25);
							Point3d ptBottCor2=ptBottCor1+vx[0]*U(450);
							Point3d ptTopCor2=ptBottCor2+vy[0]*U(25);
						
							
							plS45.addVertex(pTCenUp);
							plS45.addVertex(ptTopCor1);
							plS45.addVertex(ptBottCor1);
							plS45.addVertex(ptBottCor2);
							plS45.addVertex(ptTopCor2);
							plS45.addVertex(pTCenUp);
							
							Body dbS45(plS45,-vz[0]*U(1.2));
							
							Display disp(9);
							disp.draw(dbS45);
							
							//Hardware
							Hardware hS45("Strap", " " ,"S-45",0,0,1,",");
							//Nails
							Hardware hNails("Nails", " " ,"ZN40",0,0,6,",");	
						}
					}
			
					if(nPipeOp==1)
					{
					/////////////////DRILL///////////
						//Display something
						double dSize = Unit(25, "mm");
						Point3d ptDraw = _Pt0+vx[0]*U(0);
						Display dspl (-1);
						PLine pl1(_ZW);
						PLine pl2(_ZW);
	
						pl1.addVertex(ptDraw+vecaux*dSize);
						pl1.addVertex(ptDraw-vecaux*dSize);
						pl2.addVertex(ptDraw-vecaux1*dSize);
						pl2.addVertex(ptDraw+vecaux1*dSize);
	
						dspl.draw(pl1);
						dspl.draw(pl2);
								
					
						if(dDiam< (dWthHB *.5) )
						{
							Drill dllBH (_Pt0,-vy[0],dHthHB,(dDiam*.5) );
							dllBH.addMeToGenBeams(bmHB);
						}
					
						if(dDiam>=(dWthHB  *.5))
						{
							Drill dllBH (_Pt0,-vy[0],dHthHB,(dDiam*.5) );
							dllBH.addMeToGenBeams(bmHB);
							
							//Extra Beams
							Beam bmBeam1;
							bmBeam1.dbCreate(_Pt0,vy[0],vx[0],vz[0],dHthHB ,U(253),U(89),1,0,1);
							bmBeam1.setColor(3);
							_Map.setEntity("bmBeam1",bmBeam1);
							bmBeam1.assignToElementGroup(el[0],TRUE,0,'E');
							
							Beam bmBeam2;
							bmBeam2.dbCreate(_Pt0,vy[0],vx[0],vz[0],dHthHB ,U(253),U(89),1,0,-1);
							bmBeam2.setColor(3);
							_Map.setEntity("bmBeam2",bmBeam2);
							bmBeam2.assignToElementGroup(el[0],TRUE,0,'E');

							Drill dllExBm (_Pt0+vy[0]*dHthHB ,-vy[0],dHthHB,(dDiam*.5) );
							bmBeam1.addTool(dllExBm);
							bmBeam2.addTool(dllExBm);
						}
				 	}//drill
				}//bmHB for
			}//if  bmHB  lgth
		}//for  bmHeadBinder 
	}//  if nOption
}//if   bmHeadBinder
////////////HB
	
///////////////////////////////////////TP////////////
	
//body TP
if(bmTopPlate.length()>0)
{
	//HB Width
	double dWthTP=bmTopPlate[0].dD(vz[0]);
	//HB heigth
	double dHthTP=bmTopPlate[0].dD(vy[0]);
	
	//HB Width
	double dWthHB=bmHeadBinder[0].dD(vz[0]);
	Beam bmTP[0];
	if(   nOption==0  ||   nOption==2   )
	{
		for(int i=0; i<bmTopPlate.length(); i++)
		{
			bmTP.append(bmTopPlate[i]);
		
			if(bmTP.length()>0)
			{
				for(int j=0;j<bmTP.length();j++)
				{
					if(nPipeOp==0)
					{
						Line lnHouse(_Pt0-vz[0]*(dWthHB*.5),vx[0]);
						ptHouse =lnHouse.closestPointTo(_Pt0);
						
						Line lnPtHoY(ptHouse,vy[0]);
						Plane plTP(bmTP[j].ptCen(),vy[0]);
						ptMetPartTP=(lnPtHoY.intersect(plTP,U(0)));
						//ptMetPartTP.vis(2);
						
					//	ptHouse .vis(3);			
								
						//////////HOUSE/////////////////////
						if(  dWidth<   (dWthTP *.5)  )
						{
							House hsTP(ptHouse, vx[0],-vy[0],vz[0],dLength,dHthTP*2, dWidth,0,1,1,   0,_kNotRound);
							bmTP[j].addTool(hsTP); 
						}
							
						if(  dWidth>=  (dWthTP *.5)  )
						{
							House hsTP(ptHouse, vx[0],-vy[0],vz[0],dLength,dHthTP*2, dWidth,0,1,1,   0,_kNotRound);
							bmTP[j].addTool(hsTP); 
							
							PLine plS45(-vz[0]);
							
							Point3d pTCenUp=ptMetPartTP+vy[0]*(U(25)/2);
							Point3d ptTopCor1=pTCenUp-vx[0]*(U(450)/2);
							Point3d ptBottCor1=ptTopCor1-vy[0]*U(25);
							Point3d ptBottCor2=ptBottCor1+vx[0]*U(450);
							Point3d ptTopCor2=ptBottCor2+vy[0]*U(25);
						
							
							plS45.addVertex(pTCenUp);
							plS45.addVertex(ptTopCor1);
							plS45.addVertex(ptBottCor1);
							plS45.addVertex(ptBottCor2);
							plS45.addVertex(ptTopCor2);
							plS45.addVertex(pTCenUp);
							
							Body dbS45(plS45,-vz[0]*U(1.2));
							
							Display disp(9);
							disp.draw(dbS45);
							
							//Hardware
							Hardware hS45("Strap", " " ,"S-45",0,0,1,",");
							//Nails
							Hardware hNails("Nails", " " ,"ZN40",0,0,6,",");	
						}
					}
			
					if(nPipeOp==1)
					{
					/////////////////DRILL///////////
						if(dDiam< (dWthTP*.5) )
						{
							Drill dllTP (_Pt0,-vy[0],dHthTP*2,(dDiam*.5) );
							dllTP.addMeToGenBeams(bmTP);
						}
					
						if(dDiam>=(dWthTP*.5))
						{
							Drill dllTP (_Pt0,-vy[0],dHthTP*2,(dDiam*.5) );
							dllTP.addMeToGenBeams(bmTP);
						}
				 	}//drill
				}//bmHB for
			}//if  bmHB  lgth
		}//for  bmHeadBinder 
	}//  if nOption
}//if   bmHeadBinder
/////////////////////TP///////////////

//////////////////BP/////////////////////////////////////

if(bmBottomPlate.length()>0)
{
	//HB Width
	double dWthBP=bmBottomPlate[0].dD(vz[0]);
	//HB heigth
	double dHthBP=bmBottomPlate[0].dD(vy[0]);
	//HB Width
	double dWthHB=bmHeadBinder[0].dD(vz[0]);

	Beam bmBP[0];
	if(   nOption==1  ||   nOption==2   )
	{
		
		for(int i=0; i<bmBottomPlate.length(); i++)
		{
			bmBP.append(bmBottomPlate[i]);
		
			if(bmBP.length()>0)
			{
				for(int j=0;j<bmBP.length();j++)
				{
					if(nPipeOp==0)
					{
						Line lnHouse(_Pt0-vz[0]*(dWthHB*.5),vx[0]);
						ptHouse =lnHouse.closestPointTo(_Pt0);
							
						Line lnPtHoY(ptHouse,vy[0]);
						Plane plBP(bmBP[j].ptCen(),vy[0]);
						ptMetPartBP=(lnPtHoY.intersect(plBP,U(0)));
					//	ptMetPartBP.vis(2);
				//		ptHouse .vis(3);	
					
						//////////HOUSE/////////////////////
							if(dWidth>=dWthHB)
						{
							reportMessage(strErrorWidth);    
							eraseInstance();
							return;
						}

						if(  dWidth<   (dWthBP *.5)  )
						{
							House hsBP(ptHouse, vx[0],-vy[0],vz[0],dLength,U(3600), dWidth,0,1,1,   0,_kNotRound);
							bmBP[j].addTool(hsBP); 
							//normal
							//Display something
							double dSize = Unit(25, "mm");
							Point3d ptDraw = _Pt0+vx[0]*U(0);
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
						
						if(  dWidth>=  (dWthBP *.5)  )
						{
							if(dLength>U(450))
							{
								reportMessage(strError);
								eraseInstance();
								return;
							}
							House hsBP(ptHouse, vx[0],-vy[0],vz[0],dLength,U(3600), dWidth,0,1,1,   0,_kNotRound);
							bmBP[j].addTool(hsBP); 
							
							PLine plS45(-vz[0]);
							
							Point3d pTCenUp=ptMetPartBP+vy[0]*(U(25)/2);
							Point3d ptTopCor1=pTCenUp-vx[0]*(U(450)/2);
							Point3d ptBottCor1=ptTopCor1-vy[0]*U(25);
							Point3d ptBottCor2=ptBottCor1+vx[0]*U(450);
							Point3d ptTopCor2=ptBottCor2+vy[0]*U(25);
						
							
							plS45.addVertex(pTCenUp);
							plS45.addVertex(ptTopCor1);
							plS45.addVertex(ptBottCor1);
							plS45.addVertex(ptBottCor2);
							plS45.addVertex(ptTopCor2);
							plS45.addVertex(pTCenUp);
								
							Body dbS45(plS45,-vz[0]*U(1.2));
							
							Display disp(9);
							disp.draw(dbS45);
							
							//Hardware
							Hardware hS45("Strap", " " ,"S-45",0,0,1,",");
							//Nails
							Hardware hNails("Nails", " " ,"ZN40",0,0,6,",");	
						}
					}
		
					if(nPipeOp==1)
					{
						//Display something
						double dSize = Unit(25, "mm");
						Point3d ptDraw = _Pt0+vx[0]*U(0);
						Display dspl (-1);
						PLine pl1(_ZW);
						PLine pl2(_ZW);
	
						pl1.addVertex(ptDraw+vecaux*dSize);
						pl1.addVertex(ptDraw-vecaux*dSize);
						pl2.addVertex(ptDraw-vecaux1*dSize);
						pl2.addVertex(ptDraw+vecaux1*dSize);
	
						dspl.draw(pl1);
						dspl.draw(pl2);

					/////////////////DRILL///////////
						if(dDiam< (dWthBP*.5) )
						{
							Drill dllBP (_Pt0,-vy[0],U(3600),(dDiam*.5) );
							dllBP.addMeToGenBeams(bmBP);
						}
						
						if(dDiam>=(dWthBP*.5))
						{
							Drill dllBP (_Pt0,-vy[0],U(3600),(dDiam*.5) );
							dllBP.addMeToGenBeams(bmBP);
						}
				 	}//drill
				}//bmHB for
			}//if  bmHB  lgth
		}//for  bmHeadBinder 
	}//  if nOption
}//if   bmHeadBinder

	//////////////////////////////BP
	
if(el[0].bIsValid())
{
	exportWithElementDxa(el[0]);
	Map mapSub;
	mapSub.setString("Name",T("PlatePipeGuard"));
	mapSub.setInt("Qty",nNumMet);
	mapSub.setDouble("Width",U(1.2));        
	mapSub.setDouble("Length",U(450));	
	mapSub.setDouble("Height",U(25));
	mapSub.setString("Mat","");
	mapSub.setString("Grade","");
	mapSub.setString("Information","");
	mapSub.setString("Volume","");
	mapSub.setString("Profile","");
	mapSub.setString("Label","");
	mapSub.setString("Sublabel","");
	mapSub.setString("Type","S-45");   
	_Map.setMap("TSLBOM",mapSub);
}

  	


#End
#BeginThumbnail

#End
