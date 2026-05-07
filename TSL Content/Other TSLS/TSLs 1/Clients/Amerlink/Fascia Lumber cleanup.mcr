#Version 7
#BeginDescription
V: 1.2; Author: Roberto Hallo, rh@hsb-cad.com; Date: 2006/Dec/18.
V: 1.1; Author: Roberto Hallo, rh@hsb-cad.com; Date: 2006/Dec/15.
V: 1.0; Author: Roberto Hallo, rh@hsb-cad.com; Date: 2006/Dec/12.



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
// Units
U(1,"inch");

PropDouble dWidthFascia (0, U(6), T("Extra Plywood Fascia width"));
PropDouble dLengthFascia (1, U(12), T("Extra Plywood Fascia length"));
PropDouble dCutdistance (2, U(16), T("Distance from edge to cut gable soffit"));


if (_bOnInsert) 
{
	
	PrEntity ssE("Select a set of TSL ",TslInst());
	if (ssE.go()) { // let the prompt class do its job, only one run
		Entity ents[0];
		ents = ssE.set(); 
		for (int i=0; i<ents.length(); i++) {
			TslInst tsls = (TslInst) ents[i];
			_Entity.append(tsls);
		}
	}
	
	showDialog();
	return;
}//end _bOnInsert

//Colect all the "Fascia Horizontal and Angle" TSL 
TslInst arFasciaTsl[0];
for (int i=0; i<_Entity.length(); i++)
{
	TslInst  TslAux = (TslInst )_Entity[i];
	if (TslAux.bIsValid() && TslAux.scriptName() == "Fascia Horizontal and Angled" )
	{
		arFasciaTsl.append(TslAux);
	}
}

//reportNotice("\n"+ arFasciaTsl.length() );

//
for(int i = 0; i< arFasciaTsl.length(); i++ )
{
	if(arFasciaTsl[i].map().getInt("nType") == TRUE)
	{
		Map MapTsl = arFasciaTsl[i].map();
		
		Map SubMap = MapTsl.getMap("__hsbCAD");
		//Map SubMap;
		
		if(SubMap.hasEntity("TSL_1"))
		{
			Entity ent1 = SubMap.getEntity("TSL_1");
		
			TslInst tslTSL1 = (TslInst) ent1;
			
			if(tslTSL1.bIsValid())
			{
				Map MapTSL_1 = tslTSL1.map();
		
				//Get Fascia Beam from TSL at left
				Entity entbmFascia = MapTSL_1.getEntity("bmFascia");
				Beam bmFascia = (Beam) entbmFascia;
		
				//Get Soffit Beam from TSL at left
				Entity entbmSoffit = MapTSL_1.getEntity("bmSoffit");
				Beam bmSoffit = (Beam) entbmSoffit;
		
				//Get Soffit Beam from TSL at left
				Entity entbmRake;
				Beam bmRake;
		
				if(MapTSL_1.hasEntity("bmRake"))
				{
				 	entbmRake = MapTSL_1.getEntity("bmRake");
					bmRake = (Beam) entbmRake;
				}
			
				//Get Gable Trim Beam from TSL at left (angled)
				Entity entbmGTrim = MapTSL_1.getEntity("bmGTrim");
				Beam bmGTrim = (Beam) entbmGTrim;

				//Get Beams from TSL (Horizontal)
				Entity entbmHoriFascia = MapTsl.getEntity("bmFascia");
				Beam bmHoriFascia = (Beam) entbmHoriFascia;
			
				Entity entbmHoriSoffit = MapTsl.getEntity("bmSoffit");
				Beam bmHoriSoffit = (Beam) entbmHoriSoffit;
			
				bmHoriFascia.stretchDynamicTo(bmFascia);
				bmHoriSoffit.stretchDynamicTo(bmFascia);
			
				//bmSoffit.stretchDynamicTo(bmHoriSoffit);
				bmGTrim.stretchDynamicTo(bmHoriSoffit);
			
				if(MapTSL_1.hasEntity("bmRake"))
				{
					bmRake.stretchDynamicTo(bmHoriFascia);
				}
			
				//Cut for fascia
				Point3d ptPt0 = MapTsl.getPoint3d("_Pt0");
				//ptPt0.vis();
				double dBmHoriWidth = MapTsl.getDouble("dBmHoriWidth");
				double dBmVerWidth = MapTsl.getDouble("dBmVerWidth");
				double dBmVerHei = MapTsl.getDouble("dBmVerHei");
				double dBmHoriHei = MapTsl.getDouble("dBmHoriHei");
				double dBmRakeHeight = MapTsl.getDouble("dBmRakeHeight");
				Vector3d vecOut1 = MapTSL_1.getVector3d("vecOut1");
				vecOut1.normalize();
				vecOut1.vis(ptPt0);	
			
				Vector3d vecBmZ = _ZW.crossProduct(vecOut1);
				vecBmZ.normalize();
				vecBmZ.vis(ptPt0);	
							
				Cut ctFascia (ptPt0 - vecOut1*dCutdistance, vecOut1);
				bmSoffit.addToolStatic(ctFascia);
			
				//Create Soffit of Plywood
				Beam bmSoffiPly;
				bmSoffiPly.dbCreate(ptPt0 - _ZW*(dBmRakeHeight ) - vecOut1*(dBmVerHei + dBmHoriWidth) + vecBmZ*U(0.375),vecBmZ,-vecOut1,_ZW, dLengthFascia, dWidthFascia, U(0.375),1,1,1 );
				bmSoffiPly.setMaterial("plywood");
				bmSoffiPly.setName("soffit");
				bmSoffiPly.setColor(32);
			
				//Create Soffit of Plywood Vertical
				Beam bmSoffitPlyVer;
				bmSoffitPlyVer.dbCreate(ptPt0 - _ZW*(dBmVerWidth) - vecOut1*(dBmVerHei + dBmHoriWidth+ dWidthFascia) + vecBmZ*U(0.375),_ZW,-vecOut1,vecBmZ, U(1), U(0.375),dLengthFascia ,1,1,1 );
				bmSoffitPlyVer.setColor(32);
				bmSoffitPlyVer.setMaterial("plywood");
				bmSoffitPlyVer.setName("soffit");
				bmSoffitPlyVer.stretchDynamicTo(bmSoffit);
			
				Cut ctAlign (ptPt0 - _ZW*dBmVerWidth, -_ZW );
				bmFascia.addToolStatic(ctAlign);
			
				//Cut Gable Trim
				Cut ctGTrim (ptPt0 - vecOut1*(dBmVerHei + dBmHoriWidth+ dWidthFascia+ U(0.375)), vecOut1);
				bmGTrim.addToolStatic(ctGTrim);
					
				//Create Triangular Soffit 
				Body bdFascia = bmFascia .envelopeBody(TRUE,TRUE);
				bdFascia.vis(2);
				Line lnFascia (ptPt0  - _ZW*(dBmVerWidth-U(0.01)) + vecBmZ*U(0.01), vecOut1);
				lnFascia.vis();
			
				Point3d ptFasciaInt [] = bdFascia.intersectPoints(lnFascia);
				Point3d ptTriFascia = ptFasciaInt [0];
			
				double ddist= abs(-vecOut1.dotProduct(ptPt0 - ptTriFascia));
			
				Beam bmTriSoffit;
				bmTriSoffit.dbCreate(ptTriFascia -  vecOut1*(dBmVerHei + dBmHoriWidth+ dWidthFascia + U(0.375) - ddist), _ZW,  vecOut1, vecBmZ, U(36), (dBmVerHei + dBmHoriWidth+ dWidthFascia + U(0.375) - ddist), U(0.375), 1,1,1);
				bmTriSoffit.setColor(32);
				bmTriSoffit.setMaterial("plywood");
				bmTriSoffit.setName("soffit");
			
				Vector3d vz  = MapTSL_1.getVector3d("vz");
				vz.normalize();
				//vz.vis(ptPt0);	
			
				Cut ctTriSoffit (ptTriFascia, vz);
				bmTriSoffit.addToolStatic(ctTriSoffit);
			
				//Strech Horizontal Fascia to Triangular Soffit
				bmHoriSoffit.stretchDynamicTo(bmTriSoffit);
			
				//Cut Rake			
				if(MapTSL_1.hasEntity("bmRake"))
				{
					Body bdRake = bmRake.envelopeBody();
					Body bdHoriSoffit = bmHoriSoffit.envelopeBody();
				
					if(bdRake.hasIntersection(bdHoriSoffit))
					{
						//Cut Rake
						Cut ctRake (ptPt0 - _ZW * (dBmVerWidth-dBmHoriHei), -_ZW);
						bmRake.addToolStatic(ctRake);
					}//end if
				
				}//end if
				
			}//end if(IsValid)
						
		}//end if (TSL_1)
		
		//----------------------------------------------------------------------
		
		if(SubMap.hasEntity("TSL_2"))
		{
			Entity ent2 = SubMap.getEntity("TSL_2");
		
			TslInst tslTSL2 = (TslInst) ent2;
			
			if(tslTSL2.bIsValid())
			{
				Map MapTSL_2 = tslTSL2.map();
		
				//Get Fascia Beam from TSL at left
				Entity entbmFascia = MapTSL_2.getEntity("bmFascia");
				Beam bmFascia = (Beam) entbmFascia;
		
				//Get Soffit Beam from TSL at left
				Entity entbmSoffit = MapTSL_2.getEntity("bmSoffit");
				Beam bmSoffit = (Beam) entbmSoffit;
		
				//Get Soffit Beam from TSL at left
				Entity entbmRake;
				Beam bmRake;
		
				if(MapTSL_2.hasEntity("bmRake"))
				{
				 	entbmRake = MapTSL_2.getEntity("bmRake");
					bmRake = (Beam) entbmRake;
				}
			
				//Get Gable Trim Beam from TSL at left
				Entity entbmGTrim = MapTSL_2.getEntity("bmGTrim");
				Beam bmGTrim = (Beam) entbmGTrim;

				//Get Beams from TSL (Horizontal)
				Entity entbmHoriFascia = MapTsl.getEntity("bmFascia");
				Beam bmHoriFascia = (Beam) entbmHoriFascia;
			
				Entity entbmHoriSoffit = MapTsl.getEntity("bmSoffit");
				Beam bmHoriSoffit = (Beam) entbmHoriSoffit;
			
				bmHoriFascia.stretchDynamicTo(bmFascia);
				//bmHoriSoffit.stretchDynamicTo(bmFascia);
			
				bmSoffit.stretchDynamicTo(bmHoriSoffit);
				bmGTrim.stretchDynamicTo(bmHoriSoffit);
			
				if(MapTSL_2.hasEntity("bmRake"))
				{
					bmRake.stretchDynamicTo(bmHoriFascia);
					//bmRake.stretchDynamicTo(bmHoriSoffit);
			
				}//end if
			
				//Cut for fascia
				//Point3d PtGrips1= MapTsl.getPoint3d("arPtGrips1");
				//PtGrips1.vis();
				Point3d PtGrips1= MapTSL_2.getPoint3d("_Pt0");
				double dBmHoriWidth = MapTsl.getDouble("dBmHoriWidth");
				double dBmVerWidth = MapTsl.getDouble("dBmVerWidth");
				double dBmVerHei = MapTsl.getDouble("dBmVerHei");
				double dBmHoriHei = MapTsl.getDouble("dBmHoriHei");
				double dBmRakeHeight = MapTsl.getDouble("dBmRakeHeight");
				Vector3d vecOut1 = MapTSL_2.getVector3d("vecOut1");
				vecOut1.normalize();
				vecOut1.vis(PtGrips1);	
			
				Vector3d vecBmZ = vecOut1.crossProduct(_ZW);
				vecBmZ.normalize();
				vecBmZ.vis(PtGrips1);	
							
				Cut ctFascia (PtGrips1- vecOut1*dCutdistance, vecOut1);
				bmSoffit.addToolStatic(ctFascia);
			
				//Create Soffit of Plywood
				Beam bmSoffiPly;
				bmSoffiPly.dbCreate(PtGrips1 - _ZW*(dBmRakeHeight) - vecOut1*(dBmVerHei + dBmHoriWidth) + vecBmZ*U(0.375),vecBmZ,-vecOut1,_ZW, dLengthFascia, dWidthFascia, U(0.375),1,1,1 );
				bmSoffiPly.setColor(32);
			
				//Create Soffit of Plywood Vertical
				Beam bmSoffitPlyVer;
				bmSoffitPlyVer.dbCreate(PtGrips1 - _ZW*(dBmVerWidth) - vecOut1*(dBmVerHei + dBmHoriWidth+ dWidthFascia) + vecBmZ*U(0.375),_ZW,-vecOut1,vecBmZ, U(1), U(0.375),dLengthFascia ,1,1,1 );
				bmSoffitPlyVer.setColor(32);
				bmSoffitPlyVer.stretchDynamicTo(bmSoffit);
			
				Cut ctAlign (PtGrips1 - _ZW*dBmVerWidth, -_ZW );
				bmFascia.addToolStatic(ctAlign);
			
				//Cut Gable Trim
				Cut ctGTrim (PtGrips1 - vecOut1*(dBmVerHei + dBmHoriWidth+ dWidthFascia+ U(0.375)), vecOut1);
				bmGTrim.addToolStatic(ctGTrim);
			
				//Create Triangular Soffit 
				Body bdFascia = bmFascia .envelopeBody(TRUE,TRUE);
				bdFascia.vis(2);
				Line lnFascia (PtGrips1 - _ZW*(dBmVerWidth-U(0.01)) + vecBmZ*U(0.01), vecOut1);
				lnFascia.vis();
			
				Point3d ptFasciaInt [] = bdFascia.intersectPoints(lnFascia);
				Point3d ptTriFascia = ptFasciaInt [0];
			
				double ddist= abs(-vecOut1.dotProduct(PtGrips1 - ptTriFascia));
			
				Beam bmTriSoffit;
				bmTriSoffit.dbCreate(ptTriFascia -  vecOut1*(dBmVerHei + dBmHoriWidth+ dWidthFascia + U(0.375) - ddist), _ZW,  vecOut1, vecBmZ, U(36), (dBmVerHei + dBmHoriWidth+ dWidthFascia + U(0.375) - ddist), U(0.375), 1,1,1);
				bmTriSoffit.setColor(32);
				bmTriSoffit.setMaterial("plywood");
				bmTriSoffit.setName("soffit");
			
				Vector3d vz  = MapTSL_2.getVector3d("vz");
				vz.normalize();
				//vz.vis(ptPt0);	
			
				Cut ctTriSoffit (ptTriFascia, vz);
				bmTriSoffit.addToolStatic(ctTriSoffit);
			
				//Strech Horizontal Fascia to Triangular Soffit
				bmHoriSoffit.stretchDynamicTo(bmTriSoffit);
			
				//Cut Rake			
				if(MapTSL_2.hasEntity("bmRake"))
				{
					Body bdRake = bmRake.envelopeBody();
					Body bdHoriSoffit = bmHoriSoffit.envelopeBody();
				
					if(bdRake.hasIntersection(bdHoriSoffit))
					{
						//Cut Rake
						Cut ctRake (PtGrips1 - _ZW * (dBmVerWidth-dBmHoriHei), -_ZW);
						bmRake.addToolStatic(ctRake);
					}//end if
				
				}//end if
				
			}// end if (IsValid)

		}//end if (TSL_2)
			
	}//end if (Is Eave type)
	
}

for(int i = 0; i< arFasciaTsl.length(); i++ )
{
	arFasciaTsl[i].dbErase();
}

eraseInstance();





#End
#BeginThumbnail




#End
