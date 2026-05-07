#Version 7
#BeginDescription
v:1.2: initial version (13/Sep/2006) 
Author: Santiago Ramírez (sr@hsb-cad.com)
Quito-Ecuador

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(29/Aug/2006) 
version 1.1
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
//v:1.0: initial version (29/Ag/2006) 
//Author: Santiago Ramírez (sr@hsb-cad.com)

//Modified by: Santiago Ramírez (sr@hsb-cad.com)
//date:(15/Sep/2006) 
//version 1.2


U(1,"mm");
PropString prStrTypes(0,_BeamTypes,T("Beam Types"));
int ntype=_BeamTypes.find(prStrTypes);

PropDouble dBmLen(0,U(300),T("Beam length"));


int nSplitOp[]={1,2,3};
PropInt nSplit (0, nSplitOp, T("Split number"));


String strDistribution[]={T("Evenly"),T("Input Space")};
PropString prStrDistrib(1,strDistribution,T("Distribution"));
int nDist=strDistribution.find(prStrDistrib);


PropDouble dSep(1,U(0),T("Input Space"));
double dSeparation=dSep;
//if(nDist==0)
	//dSeparation=0;
PropDouble dDelta(2,U(0),T("Delta"));


PropString strPatternName (2,"JIS_WOOD", T("|Pattern Name|"));
PropDouble dScale1 (3,U(10),T("|Pattern Scale|"));
PropInt nColor (1,-1,T("|Color|"));

String strhutchYesNo[]={T("Yes"),T("No")};
PropString prStrHatch(3,strhutchYesNo,T("Hatch Section"));
int nHatch=strhutchYesNo.find(prStrHatch);



if(_bOnInsert){
	
	showDialogOnce();
	PrEntity ssE(T("Select a set of beams"),Beam());
	if( ssE.go() ) {
	_Beam= ssE.beamSet();
	}
	return;
}

dBmLen.setReadOnly(TRUE);
nSplit.setReadOnly(TRUE);
prStrDistrib.setReadOnly(TRUE);
dSep.setReadOnly(TRUE);
dDelta.setReadOnly(TRUE);

	TslInst tsl;
	String sScriptName= "BeamHatch"; // name of the script;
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

	lstPropString.append(strPatternName );
	lstPropDouble.append(dScale1 );
	lstPropInt.append (nColor);			
		
//one wall unless
if(_Beam.length()<1)
{
	eraseInstance();
	return;
}


	
if(dBmLen<U(300)  || dBmLen>U(400))
{
	reportMessage ("\n"+T("Beam length  must be between 300 and  400"));
	eraseInstance();
	return;
}

Beam Bm[0];
for(int i=0;i<_Beam.length();i++)
{
	if(_Beam[i].type()==ntype)
		Bm.append(_Beam[i]);
}

Vector3d vecXSp;
double dBmLenTot=0;		

for(int i=0;i<Bm.length();i++)
{
	Element el =Bm[i].element();
	TslInst tslIns1[]=el.tslInstAttached();
	for(int i=0;i<tslIns1.length(); i++)
	{
		if(tslIns1[i].bIsKindOf(TslInst()))
		{
			if(tslIns1[i].scriptName()=="BeamHatch")
			{
				tslIns1[i].dbErase();
			}
		}
	}
}

for (int i=0;i<Bm.length();i++)
{	
	int flag=0;
	Element el =Bm[i].element();
	if(el.bIsValid())
	{
		flag=1;
	}
	
	vecXSp=Bm[i].vecX();
	if(vecXSp.dotProduct(_ZW)>0)
		vecXSp=-vecXSp;
			
	dBmLenTot=Bm[i].dL();

	_Pt0=Bm[i].ptCen();
	
	//original beam ptTop, ptBott, and ptToppermanent
	Point3d ptTopFixed=Bm[i].ptCen()-vecXSp*(dBmLenTot*.5);
	Point3d ptTop=ptTopFixed+vecXSp*dDelta;
	
	Point3d ptBott=Bm[i].ptCen()+vecXSp*(dBmLenTot*.5);
	//ptBott.vis(0);
	////////////////
		
	//making the split
	if(nSplit!=1)
	{
			/////////   2
		if( nSplit==2)
		{
			//order without custom separation 
			if(nDist==0&&dSep==0)
			{
				//Bm1
				Point3d ptBm1Bot=ptTop+vecXSp*dBmLen;
				//ptBm1Bot.vis(3);
				//Bm2
				Point3d ptBm2Top=ptBott-vecXSp*dBmLen;
				//ptBm2Top.vis(3);
					
				if(Bm[i].vecX().dotProduct(_ZW)>0)
				{
					//excessive beam
					////////
					Beam bmEx1 =Bm[i].dbSplit(ptBm2Top,ptBm2Top);
					Beam bmEx2 =bmEx1.dbSplit(ptBm1Bot ,ptBm1Bot );
					bmEx1.dbErase();
				
					if(dDelta>0)
					{
						//excessive beam
						////////
						Beam bmEx3=bmEx2 .dbSplit(ptTop,ptTop);
						bmEx3.dbErase();
					}
						
					//Bm[i]
					//bmEx2
					if(nHatch==0)
					{
						if(flag==1)
						{
							Bm[i].assignToElementGroup(el,TRUE,0,'E');
							bmEx2.assignToElementGroup(el,TRUE,0,'E');
						}
							
						lstBeams.setLength(0);
						lstBeams.append(Bm[i]);
						tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
					
						lstBeams.setLength(0);
						lstBeams.append(bmEx2);
						tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
					}
				}
				else
				{
					if(dDelta==0)
					{
						Beam bmEx1 =Bm[i].dbSplit(ptBm1Bot,ptBm1Bot);
						Beam bmEx2 =bmEx1.dbSplit(ptBm2Top,ptBm2Top);
						bmEx1.dbErase();
						
						//Bm[i]
						//bmEx2
						if(nHatch==0)
						{
							if(flag==1)
							{
								Bm[i].assignToElementGroup(el,TRUE,0,'E');
								bmEx2.assignToElementGroup(el,TRUE,0,'E');
							}
							
							lstBeams.setLength(0);
							lstBeams.append(Bm[i]);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						
							lstBeams.setLength(0);
							lstBeams.append(bmEx2);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						}
					}
					
					if(dDelta>0)
					{
						Beam bmEx1 =Bm[i].dbSplit(ptTop,ptTop);
						Bm[i].dbErase();
						Beam bmEx2 =bmEx1.dbSplit(ptBm1Bot,ptBm1Bot);
						Beam bmEx3 =bmEx2.dbSplit(ptBm2Top,ptBm2Top);
						bmEx2.dbErase();
					
						//bmEx1
						//bmEx3
						if(nHatch==0)
						{
							if(flag==1)
							{
								bmEx1.assignToElementGroup(el,TRUE,0,'E');
								bmEx3.assignToElementGroup(el,TRUE,0,'E');
							}
							lstBeams.setLength(0);
							lstBeams.append(bmEx1);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						
							lstBeams.setLength(0);
							lstBeams.append(bmEx3);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						}
					}
				}
			}
			//withcustom separation
			else
			{	
				//Bm1
				Point3d ptBm1Bot=ptTop+vecXSp*dBmLen;
				ptBm1Bot.vis(0);
				
				//Bm2
				Point3d ptBm2Top=ptBm1Bot+vecXSp*dSeparation;
				Point3d ptBm2Bot=ptBm2Top+vecXSp*dBmLen;
				
				if(Bm[i].vecX().dotProduct(_ZW)>0)
				{
						//excessive beam
					////////
					Beam bmEx1 =Bm[i].dbSplit(ptBm2Bot,ptBm2Bot);
					Bm[i].dbErase();
					Beam bmEx2 =bmEx1.dbSplit(ptBm2Top,ptBm2Top);
					Beam bmEx3 =bmEx2.dbSplit(ptBm1Bot,ptBm1Bot);
					bmEx2.dbErase();
					
					if(dDelta>0)
					{
						//excessive beam
						////////
						Beam bmEx4 =bmEx3 .dbSplit(ptTop,ptTop);
						bmEx4.dbErase();
					}
									
					//bmEx1
					//bmEx3
					if(nHatch==0)
					{
						if(flag==1)
						{
							bmEx1.assignToElementGroup(el,TRUE,0,'E');
							bmEx3.assignToElementGroup(el,TRUE,0,'E');
						}
						
						lstBeams.setLength(0);
						lstBeams.append(bmEx1);
						tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
					
						lstBeams.setLength(0);
						lstBeams.append(bmEx3);
						tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
					}
				}
				else
				{
					if(dDelta==0)
					{
						Beam bmEx1 =Bm[i].dbSplit(ptBm1Bot,ptBm1Bot);
						Beam bmEx2 =bmEx1.dbSplit(ptBm2Top,ptBm2Top);
						bmEx1.dbErase();
						Beam bmEx3 =bmEx2.dbSplit(ptBm2Bot,ptBm2Bot);
						bmEx3.dbErase();
						
						//Bm[i].
						//bmEx2
						
						if(nHatch==0)
						{
							if(flag==1)
							{
								Bm[i].assignToElementGroup(el,TRUE,0,'E');
								bmEx2.assignToElementGroup(el,TRUE,0,'E');
							}
							lstBeams.setLength(0);
							lstBeams.append(Bm[i]);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
					
							lstBeams.setLength(0);
							lstBeams.append(bmEx2);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						}
					}
					
					if(dDelta>0)
					{
						Beam bmEx1 =Bm[i].dbSplit(ptTop,ptTop);
						Bm[i].dbErase();
						Beam bmEx2 =bmEx1.dbSplit(ptBm1Bot,ptBm1Bot);
						Beam bmEx3 =bmEx2.dbSplit(ptBm2Top,ptBm2Top);
						bmEx2.dbErase();
						Beam bmEx4 =bmEx3.dbSplit(ptBm2Bot,ptBm2Bot);
						bmEx4.dbErase();
						
						//bmEx1
						//bmEx3
						if(nHatch==0)
						{
							if(flag==1)
							{
								bmEx1.assignToElementGroup(el,TRUE,0,'E');
								bmEx3.assignToElementGroup(el,TRUE,0,'E');
							}
							lstBeams.setLength(0);
							lstBeams.append(bmEx1);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
					
							lstBeams.setLength(0);
							lstBeams.append(bmEx3);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						}
					}
				}
			}
		}
			
		////////    3
		if( nSplit==3)
		{
			//order without custom separation 
			if(nDist==0&&dSep==0)
			{
				//Bm1
				Point3d ptBm1Bot=ptTop+vecXSp*dBmLen;
				//Bm3
				Point3d ptBm3Top=ptBott-vecXSp*dBmLen;
				//ptBm3Top.vis(0);			
				//Bm2
				Vector3d vecBm2Pos(ptBm1Bot-ptBm3Top);
				//cental point of Bm2 location
				Point3d ptRefBm2ptCen=ptBm1Bot+vecXSp*(vecBm2Pos.length()*.5);
				
				Point3d ptBm2Top=ptRefBm2ptCen-vecXSp*(dBmLen*.5);
				//ptBm2Top.vis();
				Point3d ptBm2Bot=ptRefBm2ptCen+vecXSp*(dBmLen*.5);
				//ptBm2Bot.vis();
				
				if(Bm[i].vecX().dotProduct(_ZW)>0)
				{
					//excessive beam
					////////
					Beam bmEx1 =Bm[i].dbSplit(ptBm3Top,ptBm3Top);
					Beam bmEx2=bmEx1.dbSplit(ptBm2Bot,ptBm2Bot);
					bmEx1.dbErase();
					Beam bmEx3=bmEx2.dbSplit(ptBm2Top,ptBm2Top);
					Beam bmEx4=bmEx3.dbSplit(ptBm1Bot,ptBm1Bot);
					bmEx3.dbErase();
					
					if(dDelta>0)
					{
			//			excessive beam
						////////
						Beam bmEx5 =bmEx4.dbSplit(ptTop,ptTop);
						bmEx5 .dbErase();
					}
					
					//Bm[i]
					//bmEx2
					//bmEx4
					if(nHatch==0)
					{	
						if(flag==1)
						{
							Bm[i].assignToElementGroup(el,TRUE,0,'E');
							bmEx2.assignToElementGroup(el,TRUE,0,'E');
							bmEx4.assignToElementGroup(el,TRUE,0,'E');
						}
						
						lstBeams.setLength(0);
						lstBeams.append(Bm[i]);
						tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						
						lstBeams.setLength(0);
						lstBeams.append(bmEx2);
						tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						lstBeams.setLength(0);
						lstBeams.append(bmEx4);
						tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
					}
				}
					
				else
				{
					if(dDelta==0)
					{
						Beam bmEx1 =Bm[i].dbSplit(ptBm1Bot,ptBm1Bot);
						Beam bmEx2 =bmEx1.dbSplit(ptBm2Top,ptBm2Top);
						bmEx1.dbErase();
						Beam bmEx3 =bmEx2.dbSplit(ptBm2Bot,ptBm2Bot);
						Beam bmEx4 =bmEx3.dbSplit(ptBm3Top,ptBm3Top);
						bmEx3.dbErase();
												
						//Bm[i]	
						//bmEx2
						//bmEx4
						if(nHatch==0)
						{
							if(flag==1)
							{
								Bm[i].assignToElementGroup(el,TRUE,0,'E');
								bmEx2.assignToElementGroup(el,TRUE,0,'E');
								bmEx4.assignToElementGroup(el,TRUE,0,'E');
							}

							lstBeams.setLength(0);
							lstBeams.append(Bm[i]);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						
							lstBeams.setLength(0);
							lstBeams.append(bmEx2);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);

							lstBeams.setLength(0);
							lstBeams.append(bmEx4);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						}
					}
				
					if(dDelta>0)
					{
						Beam bmEx1 =Bm[i].dbSplit(ptTop,ptTop);
						Bm[i].dbErase();
						Beam bmEx2 =bmEx1.dbSplit(ptBm1Bot,ptBm1Bot);
						Beam bmEx3 =bmEx2.dbSplit(ptBm2Top,ptBm2Top);
						bmEx2.dbErase();
						Beam bmEx4 =bmEx3.dbSplit(ptBm2Bot,ptBm2Bot);
						Beam bmEx5 =bmEx4.dbSplit(ptBm3Top,ptBm3Top);
						bmEx4.dbErase();
						
						//bmEx1
						//bmEx3
						//bmEx5
						if(nHatch==0)
						{
							if(flag==1)
							{
								bmEx1.assignToElementGroup(el,TRUE,0,'E');
								bmEx3.assignToElementGroup(el,TRUE,0,'E');
								bmEx5.assignToElementGroup(el,TRUE,0,'E');
							}
							lstBeams.setLength(0);
							lstBeams.append(bmEx1);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						
							lstBeams.setLength(0);
							lstBeams.append(bmEx3);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);

							lstBeams.setLength(0);
							lstBeams.append(bmEx5);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						}
					}
				}
			}
			//withcustom separation
			else
			{
				//Bm1
				Point3d ptBm1Bot=ptTop+vecXSp*dBmLen;
				//ptBm1Bot.vis();
			
				//Bm2
				Point3d ptBm2Top=ptBm1Bot+vecXSp*dSeparation;
				Point3d ptBm2Bot=ptBm2Top+vecXSp*dBmLen;
				
				//Bm3
				Point3d ptBm3Top=ptBm2Bot+vecXSp*dSeparation;
				Point3d ptBm3Bot=ptBm3Top+vecXSp*dBmLen;
				
				if(Bm[i].vecX().dotProduct(_ZW)>0)
				{
					//excessive beam
					////////
					Beam bmEx1 =Bm[i].dbSplit(ptBm3Bot,ptBm3Bot);
			//		bmEx1.setColor(1);
			//		Bm[i].setColor(0);
					Bm[i].dbErase();
					Beam bmEx2=bmEx1.dbSplit(ptBm3Top,ptBm3Top);
					Beam bmEx3=bmEx2.dbSplit(ptBm2Bot,ptBm2Bot);
					bmEx2.dbErase();
					Beam bmEx4=bmEx3.dbSplit(ptBm2Top,ptBm2Top);
					Beam bmEx5=bmEx4.dbSplit(ptBm1Bot,ptBm1Bot);
					bmEx4.dbErase();
			
					if(dDelta>0)
					{
			//			excessive beam
						////////
						Beam bmEx6 =bmEx5.dbSplit(ptTop,ptTop);
						bmEx6 .dbErase();
					}
								
					//bmEx1
					//bmEx3
					//bmEx5
					if(nHatch==0)
					{
						if(flag==1)
						{
							bmEx1.assignToElementGroup(el,TRUE,0,'E');
							bmEx3.assignToElementGroup(el,TRUE,0,'E');
							bmEx5.assignToElementGroup(el,TRUE,0,'E');
						}
						lstBeams.setLength(0);			
						lstBeams.append(bmEx1);
						tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
					
						lstBeams.setLength(0);
						lstBeams.append(bmEx3);
						tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						
						lstBeams.setLength(0);
						lstBeams.append(bmEx5);
					}	tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
				}
				else
				{
					if(dDelta==0)
					{
						Beam bmEx1 =Bm[i].dbSplit(ptBm1Bot,ptBm1Bot);
						Beam bmEx2 =bmEx1.dbSplit(ptBm2Top,ptBm2Top);
						bmEx1.dbErase();
						Beam bmEx3 =bmEx2.dbSplit(ptBm2Bot,ptBm2Bot);
						Beam bmEx4 =bmEx3.dbSplit(ptBm3Top,ptBm3Top);
						bmEx3.dbErase();
						Beam bmEx5=bmEx4.dbSplit(ptBm3Bot,ptBm3Bot);
						bmEx5.dbErase();
	
						//Bm[i]
						//bmEx2
						//bmEx4
						if(nHatch==0)
						{
							if(flag==1)
							{
								Bm[i].assignToElementGroup(el,TRUE,0,'E');
								bmEx2.assignToElementGroup(el,TRUE,0,'E');
								bmEx4.assignToElementGroup(el,TRUE,0,'E');
							}
							lstBeams.setLength(0);			
							lstBeams.append(Bm[i]);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
							
							lstBeams.setLength(0);
							lstBeams.append(bmEx2);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						
							lstBeams.setLength(0);
							lstBeams.append(bmEx4);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						}
					}
						
					if(dDelta>0)
					{
						Beam bmEx1 =Bm[i].dbSplit(ptTop,ptTop);
						Bm[i].dbErase();
						Beam bmEx2 =bmEx1.dbSplit(ptBm1Bot,ptBm1Bot);
						Beam bmEx3 =bmEx2.dbSplit(ptBm2Top,ptBm2Top);
						bmEx2.dbErase();
						Beam bmEx4 =bmEx3.dbSplit(ptBm2Bot,ptBm2Bot);
						Beam bmEx5 =bmEx4.dbSplit(ptBm3Top,ptBm3Top);
						bmEx4.dbErase();
						Beam bmEx6 =bmEx5.dbSplit(ptBm3Bot,ptBm3Bot);
						bmEx6 .dbErase();
												
						//bmEx1
						//bmEx3
						//bmEx5
						if(nHatch==0)
						{
							if(flag==1)
							{
								bmEx1.assignToElementGroup(el,TRUE,0,'E');
								bmEx3.assignToElementGroup(el,TRUE,0,'E');
								bmEx5.assignToElementGroup(el,TRUE,0,'E');
							}
							
							lstBeams.setLength(0);			
							lstBeams.append(bmEx1);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
							
							lstBeams.setLength(0);
							lstBeams.append(bmEx3);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
							
							lstBeams.setLength(0);
							lstBeams.append(bmEx5);
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						}
					}
				}
			}
		}
	}
}
eraseInstance();		

#End
#BeginThumbnail

#End
