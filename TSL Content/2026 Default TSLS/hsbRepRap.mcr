#Version 8
#BeginDescription
version value="1.14" date="10feb15" author="th@hsbCAD.de"
debug message disabled







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 14
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL repliziert bestimmte Objekte einer Replikatior-Definition
/// </summary>

/// <insert Lang=de>
/// This TSL clones certain objects of a replicator definition
/// </insert>

/// History 
///<version value="1.14" date="10feb15" author="th@hsbCAD.de"> debug message disabled </version>
// assignment and group #1

// basics and prop
	U(1,"mm");
	double dEps = U(0.1);
	String sLayerChars[] = {	"T", "I","J","Z","C", "E", "D"};
	
	String sModeKey = 	"isReplicatorDefinition";
	String sBeam2JoinKey = "Beam2Join";
	String sTools[] = {T("|Unchanged|"), T("|Stretch|"), T("|Split|"),T("|Remove on Intersection|")};	// make sure this array matches the array of RepBeamDefinition
	String sAlignments[] = {T("|Reference Side|"), T("|Axis|"), T("|Outer Side|")};	
	String sTargets[] = {T("|ByZone|"), T("|Beam|"), T("|Sheet|")};//, T("|Panel|")};	
		
// declare arrays for tsl cloning
	TslInst tslNew;
	Vector3d vUcsX = _X0;
	Vector3d vUcsY = _Y0;
	GenBeam gbAr[0];
	Entity entAr[0];
	Point3d ptAr[0];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];
	String sScriptname;
	Map mapTsl;	
	
// on mapIO
	if (_bOnMapIO)
	{
		int bDebugIO=false;
		//if (bDebugIO)reportMessage("\n" + scriptName() + " mapIO call...");
		Map mapOut,mapIn=_Map;	
		
		int nFunction = mapIn.getInt("Function");// 0 = default block query
		if (bDebugIO)reportMessage("\nFunction call " +nFunction);
		
// FUNCTION 0: block query
		if (nFunction ==0)
		{
			String sBlockName = mapIn.getString("Blockname");
			Entity entParent = mapIn.getEntity("Parent");
			Entity entElement = mapIn.getEntity("Element");
			
			Vector3d vx,vy,vz;
			Point3d ptOrg = _PtW+mapIn.getVector3d("vecOrg");;//mapIn.getPoint3d("ptOrg");
			if (mapIn.hasVector3d("vx"))
			{
				vx = mapIn.getVector3d("vx");
				vy = mapIn.getVector3d("vy");
				vz = mapIn.getVector3d("vz");
			}		
			
			
			Element el;
			if (entElement.bIsValid() && entElement.bIsKindOf(Element()))
				el = (Element)entElement;
				
		// get defining block,a potetial repRuleDefinition TSL and replication definitions
			int nSelectionMethod;
			Block block(sBlockName);
			
		// get block tsl's	
			TslInst tsls[] = block.tslInst();
			TslInst tslReplications[0];// a list of tsls which need to be replicated
			for (int i=0;i<tsls.length();i++)
			{
				TslInst tsl = tsls[i];
				Map map = tsl.map();
				if (map.getInt("noRep"))continue;
				if (tsl.scriptName().makeUpper() == "hsbRepRule".makeUpper())
				{
					nSelectionMethod = map.getInt("SelectionMethod");
					mapTsl = map;
					//if (bDebugIO)
					
				// assignment and group #1
					if (map.hasString("LayerChar"))	mapOut.setString("LayerChar", map.getString("LayerChar"));	// the group char
					if (tsl.propString(5)!="")			mapOut.setString("add2Group", tsl.propString(5));				// the additional group to be linked to	
				}
				else
				{
					tslReplications.append(tsl);
					if (bDebugIO)reportMessage("\n      " +tsls[i].scriptName() + " to be replicated");
				}
			}
			
		// get block beams to clone 
			Beam beams[]= block.beam();
			Map mapGenBeamClones,mapJoins;			
			for (int i=0;i<beams.length();i++)
			{
				Beam bm = beams[i];
				if (bm.bIsDummy())continue;
				
			// collect potential beam replication definition
				TslInst tslRepDef;	
				for (int t=0;t<tslReplications.length();t++)
				{
					TslInst tsl = 	tslReplications[t];
					Map map = tsl.map();
					if (map.getInt(sModeKey) && tsl.beam().find(bm)>-1)
					{
						tslRepDef=tsl;
						//tslReplications.removeAt(t);
						break;
					} 
				}	
	
				Map map = bm.subMap("RepRelation");
				double dX = bm.solidLength();
				double dY = bm.solidWidth();
				double dZ = bm.solidHeight();
				double dZFlag = map.getDouble("ZFlag");
				double dZOffset = map.getDouble("Zoffset");	
				
				/* not supported yet
			// get properties of beam alignment
				Vector3d vySeg;
				double dCenterOffsetThis;
				double dCenterOffsetPlate;
				double dDThis;
				double dDPlate;
				
				if (map.hasVector3d("vySeg"))
				{
					vySeg = map.getVector3d("vySeg");
					dCenterOffsetThis= map.getDouble("CenterOffsetThis");
					dCenterOffsetPlate= map.getDouble("CenterOffsetPlate");	
					dDThis= map.getDouble("dDThis");
					dDPlate= map.getDouble("dDPlate");
				}
				*/

				int nZone;
				ElemZone ez=el.zone(0);
				int nZAlignment;
				int nTool1, nTool2;
				String sTsl1, sTsl2, sEntry1, sEntry2, sMaterial=bm.material();
				if (tslRepDef.bIsValid() && el.bIsValid())
				{
					TslInst tsl = tslRepDef;
					nZone = tsl.propInt(0);
					ez = el.zone(nZone);
					if (bDebugIO)reportMessage("\n      " +  "definition is set to zone " + nZone);
				// get dY from replication definition
					double dY2 = tsl.propDouble(0);
					if (dY2 !=0)
					{
					// sheeting zone
						if (nZone!=0 && ez.hasVar("width")) 
							dY = ez.dVar("width");	
					// beam zone
						else 
							dY = el.dBeamHeight();							
					 	dY *= abs(dY2)+tsl.propDouble(1);
					}
				// get dZ from replication definition
					double dZ2 = tsl.propDouble(2);
					if (dZ2 !=0)
					{
					// sheeting zone
						if (nZone!=0 && ez.dH()>0)
							dZ = ez.dH();	
					// beam zone
						else
							dZ = el.dBeamWidth();							
					 	dZ = dZ*abs(dZ2)+tsl.propDouble(3);
					}
				// get dZ-Offset from replication definition
					dZOffset = tsl.propDouble(3);	
					
				// get alignment
					
					int nAlignment = sAlignments.find(tsl.propString(7))-1;
					if (nAlignment>-2)nZAlignment=nAlignment;
				
				// get tools and declared tsl's
					nTool1 = sTools.find(tsl.propString(1));
					sTsl1 = tsl.propString(2);	
					sEntry1= tsl.propString(3);										
					nTool2 = sTools.find(tsl.propString(4));
					sTsl2 = tsl.propString(5);	
					sEntry2= tsl.propString(6);
					
				// override material if none was declared in source
					if (sMaterial =="") sMaterial = ez.material();
				}
				
				CoordSys cs2ms;
				cs2ms.setToAlignCoordSys(_PtW,_XW,_YW,_ZW, ptOrg, vx,vy,vz);
				
				Beam bmNew;
				bmNew.dbCreate(bm.ptCen(),bm.vecX(),bm.vecY(),bm.vecZ(), dX, dY, dZ, 0,0,0);
				bmNew.setColor(bm.color());
				bmNew.setGrade(bm.grade());
				bmNew.setLabel(bm.label());
				bmNew.setSubLabel(bm.subLabel());			
				bmNew.setMaterial(sMaterial);
				bmNew.assignToElementGroup(el,true,0,'Z');	
	
				bmNew.transformBy(cs2ms);
	
			// relation is defined to center line of zone + potential offset
				Point3d pt = ez.ptOrg()+ez.vecZ()*(.5*ez.dH()+dZOffset-nZAlignment*.5*dZ);
				bmNew.transformBy(el.vecZ()*el.vecZ().dotProduct(pt-bmNew.ptCen()));


			// stretch if selected
				if (nTool1==1 || nTool1==2)
				{
					Map mapIO;	
					mapIO.setInt("Function",1);
					mapIO.setEntity("Element",el);
					mapIO.setEntity("Beam",bmNew);
					mapIO.setVector3d("vecDir", bmNew.vecX());
					
				// request tsl insertion
					String sScriptName = sTsl1;
					if (sScriptName .length()>0)
					{
						String sEntry = sEntry1;
						mapIO.setString("TslName",sScriptName);
						String sEntries[] = TslInst().getListOfCatalogNames(sScriptName);
						if (sEntry.length()>0 && sEntries.find(sEntry)>-1) mapIO.setString("EntryName",sEntry);	
					}	
					TslInst().callMapIO(scriptName(), mapIO);
				}
				if (nTool2==1 || nTool2==2)
				{
					Map mapIO;	
					mapIO.setInt("Function",1);
					mapIO.setEntity("Element",el);
					mapIO.setEntity("Beam",bmNew);
					mapIO.setVector3d("vecDir", -bmNew.vecX());	
					
				// request tsl insertion
					String sScriptName = sTsl2;
					if (sScriptName .length()>0)
					{
						String sEntry = sEntry2;
						mapIO.setString("TslName",sScriptName);
						String sEntries[] = TslInst().getListOfCatalogNames(sScriptName);
						if (sEntry.length()>0 && sEntries.find(sEntry)>-1) mapIO.setString("EntryName",sEntry);	
					}						
					TslInst().callMapIO(scriptName(), mapIO);
				}
				mapGenBeamClones.appendEntity("GenBeamClone",bmNew);
			
			// split if selected
				if (nTool2==2)
				{
					Map mapIO, mapNewJoins;			
					
					mapIO.setInt("Function",2);
					mapIO.setEntity("Element",el);
					mapIO.setEntity("Beam",bmNew);					
					TslInst().callMapIO(scriptName(), mapIO);
					
					mapNewJoins = mapIO.getMap(sBeam2JoinKey+"[]");	
					for (int m=0;m<mapNewJoins.length();m++)
						mapJoins.appendMap(sBeam2JoinKey, mapNewJoins.getMap(m));

					reportMessage("\n      split reports joins " + mapJoins.length() + "\n   " + mapJoins);	
					//mapOut.setMap(sBeam2JoinKey, mapJoins));			
				} 
				
			
				
			}// next i beam		
			mapOut.setMap("GenBeamClone[]",mapGenBeamClones);
			mapOut.setMap(sBeam2JoinKey+"[]",mapJoins);
				
		// clone dependent replication definitions
			Map mapChilds;
			{
			// append the model tsl to the replication tsl
				entAr.append(entParent);
				if (el.bIsValid()) entAr.append(el);
				int nNumEnts = entAr.length();
			// loop all replication definitions
				for (int i=0;i<tslReplications.length();i++)
				{
					TslInst tslRepClone;
					sScriptname = 	tslReplications[i].scriptName();
					Map mapProps = tslReplications[i].mapWithPropValues();
					mapTsl = Map();
					mapTsl = tslReplications[i].map();
					mapTsl.setInt("isBlockDef",0);
					
					entAr.setLength(nNumEnts);
					entAr.append(tslReplications[i]);		
					ptAr.setLength(0);	
									
				// preset properties. This approach requires that the tsl's used follow the convention that all properties are indexed from 0 to n without any index skip
					nArProps.setLength(0);
					dArProps.setLength(0);
					sArProps.setLength(0);
					int nNumProps = tslReplications[i].getListOfPropNames().length();	
					for (int x=0;x<nNumProps;x++)
					{
						if (tslReplications[i].hasPropInt(x))nArProps.append(tslReplications[i].propInt(x));
						if (tslReplications[i].hasPropDouble(x))dArProps.append(tslReplications[i].propDouble(x));
						if (tslReplications[i].hasPropString(x))sArProps.append(tslReplications[i].propString(x));
					}
					
					if(bDebugIO) reportMessage("\n       i " + i + " appending replication " +tslReplications[i].scriptName() + 
						"\n          genBeams: " + gbAr + 
						"\n          entities: " + entAr + 
						"\n          points: " + ptAr);
					
				// clone the replication definition											
					tslRepClone.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
						nArProps, dArProps, sArProps,_kModelSpace, mapTsl);

					if (tslRepClone.bIsValid())
					{
						//tslRepClone.setPropValuesFromMap(mapProps); // this approach appears to have some irregularities
					// append the clone to the list of child tsl's created
						mapChilds.appendEntity("Child",tslRepClone);
						if(bDebugIO) reportMessage("\n       i " + i + " " +sScriptname  +" replicated ");
						tslRepClone.recalc();
					}
					else if(bDebugIO) reportMessage("\n       i " + i + " " +sScriptname  +" could not be replicated on its own or tsl is not in search path");
	
				}
				mapOut.setMap("Child[]",mapChilds);
			}
		}// END function 0 block query	
		
// FUNCTION 1: find stretchTo beam of element
		else if (nFunction ==1)
		{
			Entity entElement = mapIn.getEntity("Element");
			Element el;
			if (entElement.bIsValid() && entElement.bIsKindOf(Element()))
				el = (Element)entElement;
				
			Entity entBeam = mapIn.getEntity("Beam");	
			Beam bmThis;
			if (entBeam .bIsValid() && entBeam .bIsKindOf(Beam()))
				bmThis = (Beam)entBeam;
			Vector3d vecDir=mapIn.getVector3d("vecDir");
			
		// get tsl request data
			String sTslName = mapIn.getString("TslName");
			String sEntryName =  mapIn.getString("EntryName");
			
			Beam beams[]=el.beam();
		// filter out parallel beams	
			for (int i=beams.length()-1;i>=0;i--)
			{
				Beam bm = beams[i];
				Vector3d vxBeam = bm.vecX();
				if (vxBeam.isParallelTo(vecDir) || bmThis==bm)
				{
					beams.removeAt(i);
					continue;	
				}
			}
			
		// define a test body and the ref point
			Beam bmStretchTo;
			double dDist= U(20000);
		
			Vector3d vxTest = bmThis.vecX();
			if (vecDir.isParallelTo(vxTest))vxTest = vecDir;
			Point3d ptRef = bmThis.ptCen()+vxTest*.5*bmThis.solidLength();
			
			Body bdTest(ptRef, vxTest, bmThis.vecY(), bmThis.vecZ(),dDist,bmThis.solidWidth(), bmThis.solidHeight(), 1,0,0);	
			Beam bmsIntersect[]= bdTest.filterGenBeamsIntersect(beams);

			for (int i=0;i<bmsIntersect.length();i++)
			{
				Body bd = bmsIntersect[i].envelopeBody();
				bd.intersectWith(bdTest);
				Point3d ptX = bd.ptCen();	
				double d = vecDir.dotProduct(bd.ptCen()-ptRef);
				if (d<dDist)
				{
					bmStretchTo	=bmsIntersect[i];
					dDist = d;	
				}
			}// next i intersecting beam
			
		// tool insertion
			if(bmStretchTo.bIsValid())
			{
			// stretch this beam to the detected beam	
				bmThis.stretchDynamicTo(bmStretchTo);
				// TSL
				if (sTslName.length()>0)
				{
					mapTsl = Map();
					ptAr.setLength(0);
					entAr.setLength(0);
					
					gbAr.append(bmThis);
					gbAr.append(bmStretchTo);
					tslNew.dbCreate(sTslName, vUcsX,vUcsY,gbAr, entAr, ptAr, 
						nArProps, dArProps, sArProps,_kModelSpace, mapTsl);
				// set catalog if applicable							
					if (tslNew.bIsValid() && sEntryName.length()>0)
						tslNew.setPropValuesFromCatalog(sEntryName);
				}
			}
		}// END function 1 find stretchTo beam of element
// FUNCTION 2: find split beams of element
		else if (nFunction ==2)
		{
			Entity entElement = mapIn.getEntity("Element");
			Element el;
			if (entElement.bIsValid() && entElement.bIsKindOf(Element()))
				el = (Element)entElement;
				
			Entity entBeam = mapIn.getEntity("Beam");	
			Beam bmThis;
			if (entBeam .bIsValid() && entBeam .bIsKindOf(Beam()))
				bmThis = (Beam)entBeam;
			Body bdThis = bmThis.realBody();
			
			Vector3d vecSplit = el.vecY();
			if (bmThis.vecX().isPerpendicularTo(el.vecZ()))
				vecSplit=bmThis.vecX().crossProduct(el.vecZ());
			
		// get beams
			Beam beams[]=el.beam();	
			Beam bmsIntersect[]= bmThis.envelopeBody().filterGenBeamsIntersect(beams);
			int n = bmsIntersect.find(bmThis);// remove the main beam from the list
			if (n>-1)bmsIntersect.removeAt(n);
	
		// loop all beams and see if it needs to be split
			Map mapJoins;
			for(int i=0;i<bmsIntersect.length();i++)
			{
				Beam bm = bmsIntersect[i];
				Vector3d vecSplit = bm.vecX();
				Body bd = bm.envelopeBody();
				bd.intersectWith(bdThis);
				Point3d ptA1 = bm.ptCen()-vecSplit *.5*bm.solidLength();
				Point3d ptB1 = bm.ptCen()+vecSplit *.5*bm.solidLength();
					
				Point3d pts[]=bd.extremeVertices(vecSplit);

				if (abs(vecSplit.dotProduct(pts[1]-ptB1))<dEps || abs(vecSplit.dotProduct(pts[0]-ptA1))<dEps)
				{
					reportMessage("\n   split length = " + abs(vecSplit.dotProduct(pts[0]-pts[1])));
					reportMessage("\n   split distance A  = " + abs(vecSplit.dotProduct(pts[0]-ptA1)));
					reportMessage("\n   split distance B  = " + abs(vecSplit.dotProduct(pts[1]-ptB1)));		
					bm.stretchDynamicTo(bmThis);			
					continue;	
				}


				if (pts.length()>1 && abs(vecSplit.dotProduct(pts[0]-pts[1]))>dEps)
				{
					Beam bmSplit = bm.dbSplit(pts[1],pts[0]);
					//bmSplit.setColor(i);					
					Map mapJoin;
					mapJoin.setEntity("bm0", bmSplit);
					mapJoin.setEntity("bm1", bm);
					mapJoins.appendMap(sBeam2JoinKey, mapJoin);
					
					if (0)
					{
						reportMessage("\ncreating split debug pline");
						PLine pl(pts[1],pts[0],ptA1,ptB1);
						EntPLine epl;
						epl.dbCreate(pl);
						epl.setColor(i);
					}
				}
			}
			if (mapJoins.length()>0)
			{
				mapOut.setMap(sBeam2JoinKey+"[]" ,mapJoins);	
				if (bDebugIO)reportMessage("\n   " + sBeam2JoinKey+"[]"  +" contains " + mapJoins.length());
			}		

		}// END function 2 split
// FUNCTION 3: E-Type Query
		else if (nFunction ==3)
		{
			bDebugIO=true;
			String sBlockName = mapIn.getString("Blockname");
			Entity entParent = mapIn.getEntity("Parent");
			Entity entBeam = mapIn.getEntity("Beam0");
			Beam bm=(Beam)entBeam;
			Vector3d vx,vy,vz;
			Point3d ptOrg = mapIn.getPoint3d("ptOrg");//_PtW+mapIn.getVector3d("vecOrg");;//
				
		// get defining block,a potetial repRuleDefinition TSL and replication definitions
			int nSelectionMethod;
			Block block(sBlockName);
			
		// TODO qurey ecs / block coordSys	
			
		// get block tsl's	
			TslInst tsls[] = block.tslInst();
			TslInst tslReplications[0];// a list of tsls which need to be replicated
		
		// clone dependent replication definitions
			Map mapChilds;
			for (int i=0;i<tsls.length();i++)
			{
				TslInst tsl = tsls[i];
				String s = tsl.scriptName().makeUpper();
				if (s == "hsbRepRule".makeUpper())
				{
					Map map = tsl.map();
				// collect selection method and coordSys from rule	
					nSelectionMethod = map.getInt("SelectionMethod");
					mapOut = map;
					
				// get selected beam from rule def
					Beam beams[] = tsl.beam();
					if (beams.length()>0)
						mapOut.setEntity("RuleBeam0", beams[0]);	
					
					if (bDebugIO)reportMessage("\n    Selection method is " +nSelectionMethod + " (" + scriptName() +")");
				}
				else
				{
					TslInst tslRepClone;
					tslReplications.append(tsl);
					
					mapTsl = Map();
					ptAr.setLength(0);
					entAr.setLength(0);
					gbAr.setLength(0);
					
					gbAr.append(bm);
					ptAr.append(ptOrg);
					
				// clone the replication definition											
					tslRepClone.dbCreate(tsl.scriptName(), vUcsX,vUcsY,gbAr, entAr, ptAr, 
						nArProps, dArProps, sArProps,_kModelSpace, mapTsl);

					if (tslRepClone.bIsValid())
					{
						tslRepClone.setPropValuesFromMap(tsl.mapWithPropValues());	 // this approach appears to have some irregularities
					// append the clone to the list of child tsl's created
						mapChilds.appendEntity("Child",tslRepClone);
						if(bDebugIO) reportMessage("\n       i " + i + " " +sScriptname  +" replicated ");
						tslRepClone.recalc();
					}
					else if(bDebugIO) reportMessage("\n       i " + i + " " +sScriptname  +" could not be replicated on its own");
	
				}
			}
			mapOut.setMap("Child[]",mapChilds);	
		}// END  function 3: E-Type Query			
		
		_Map=mapOut;
		if (bDebugIO)reportMessage("\n   Function " +nFunction + " reports "  + _Map);
		return;		
	}
// end mapIO	____________________________________________________________________________________________________   end mapIO








#End
#BeginThumbnail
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
I$Y2+'T'/YFO3K&T@MX$@MXEAB`X6(!1^E36JU()7>_8JE3A+9?>?_]E;
`









#End