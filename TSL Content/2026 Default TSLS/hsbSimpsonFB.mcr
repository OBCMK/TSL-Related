#Version 8
#BeginDescription
version value="1.0" date="24.10.2019" author="marsel.nakuci@hsbcad.com" 

HSB-5442 initial
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords simpson, fb, fixing band, kingspan
#BeginContents
/// <History>//region
/// <version value="1.0" date="24.10.2019" author="marsel.nakuci@hsbcad.com"> HSB-5442 initial </version>
/// </History>

/// <insert Lang=en>
/// Select entity, select properties or catalog entry and press OK
/// </insert>

/// <summary Lang=en>
/// This tsl creates 
/// </summary>

/// commands
// command to insert a G-connection
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "hsbSimpsonFB")) TSLCONTENT
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|RecalcKey|") (_TM "|UserPrompt|"))) TSLCONTENT
//endregion
	
	
//region constants 
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=_bOnDebug;
	// read a potential mapObject defined by hsbDebugController
	{ 
		MapObject mo("hsbTSLDev" ,"hsbTSLDebugController");
		if (mo.bIsValid()){Map m = mo.map(); for (int i=0;i<m.length();i++) if (m.getString(i)==scriptName()){bDebug = true;	break;}}
		if(bDebug)reportMessage("\n"+ scriptName() + " starting " + _ThisInst.handle());		
	}
	String sDefault =T("|_Default|");
	String sLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("|No|"), T("|Yes|")};
//end constants//endregion
	
	
//region properties
	
	String sProduct = "FB";
	String sProductCodes[0];
	
	sProductCodes.append(sProduct);
	sProductCodes.append(sProduct + "20A");
	sProductCodes.append(sProduct + "20S");
	
	double dLength = U(60);
	double dWidths[] ={ U(20), U(20), U(20)};
	double dThicknesses[] ={ U(0.9), U(0.9), U(1.0)};
	String sMaterials[] ={ "Galvanised Steel", "Galvanised Steel", "Stainless Steel"};
	
	// product code
	String sProductCodeName=T("|Product Code|");	
	PropString sProductCode(nStringIndex++, sProductCodes, sProductCodeName);	
	sProductCode.setDescription(T("|Defines the ProductCode|"));
	sProductCode.setCategory(category);
	
	// overall length
	String sLengthOverallName=T("|Length Overall|");	
	PropDouble dLengthOverall(nDoubleIndex++, U(80), sLengthOverallName);	
	dLengthOverall.setDescription(T("|Defines the Overall Length of the band|"));
	dLengthOverall.setCategory(category);
	
	// bend length
	String sLengthBendName=T("|LengthBend|");	
	PropDouble dLengthBend(nDoubleIndex++, U(60), sLengthBendName);	
	dLengthBend.setDescription(T("|Defines the bend Length at the bottom|"));
	dLengthBend.setCategory(category);
	
//End properties//endregion 
	
	
// bOnInsert//region
	
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
					
	// silent/dialog
		String sKey = _kExecuteKey;
		sKey.makeUpper();

		if (sKey.length()>0)
		{
			String sEntries[] = TslInst().getListOfCatalogNames(scriptName());
			for(int i=0;i<sEntries.length();i++)
				sEntries[i] = sEntries[i].makeUpper();	
			if (sEntries.find(sKey)>-1)
				setPropValuesFromCatalog(sKey);
			else
				setPropValuesFromCatalog(sLastInserted);					
		}	
		else	
			showDialog();
		
		// prompt the selection of studs where the fixing band will be applied to
		// a beam must belong to an element
		// the fixing band can only be applied to a vertical stud
		
		
	// prompt selection of beams and walls
	// prompt for selection of beams and walls
		Entity ents[0];
		PrEntity ssE(T("|Select beam(s) and wall(s)| "), Beam());
		ssE.addAllowedClass(Element());
		if (ssE.go())
			ents.append(ssE.set());
			
		Beam beams[0];
		Element elements[0];
		
		for (int i=0;i<ents.length();i++) 
		{ 
			Beam bm = (Beam) ents[i];
			if (bm.bIsValid())
			{ 
				if (beams.find(bm) < 0)
				{ 
					beams.append(bm);
				}
			}
			Element el = (Element) ents[i];
			if (el.bIsValid())
			{ 
				if(elements.find(el)<0)
				{ 
					elements.append(el);
				}
			}
		}//next i
		
		// append beams of elements at beams
		for (int i = 0; i < elements.length(); i++)
		{ 
			Element el = elements[i];
			Beam beamsEl[] = el.beam();
			for (int j=0;j<beamsEl.length();j++) 
			{ 
				Beam bm = beamsEl[j];
				if (bm.bIsValid())
				{ 
					if (beams.find(bm) < 0)
					{ 
						beams.append(bm);
					}
				}
			}//next j
		}//next i
		
		
			
		
//	// prompt for beams
//		Beam beams[0];
//		PrEntity ssE(T("|Select beam(s)|"), Beam());
//		if (ssE.go())
//			beams.append(ssE.beamSet());
//			
		for (int i = 0; i < beams.length(); i++)
		{ 
			Beam bm = beams[i];
			// get element where beam is attached
			Element el = bm.element();
			if(!el.bIsValid())
			{ 
				// beam not attached to any element
				continue;
			}
			
			// accept only those at vertical beams
			//checks if vectors parallel	
			if (abs(abs(bm.vecX().dotProduct(el.vecY())) - 1) > dEps)
			{ 
				// not parallel with vecY, reject it
				continue;
			}
			
		// create TSL
			TslInst tslNew;				Vector3d vecXTsl= _XW;			Vector3d vecYTsl= _YW;
			GenBeam gbsTsl[] = {};		Entity entsTsl[] = {};			Point3d ptsTsl[] = {_Pt0};
			int nProps[]={};			double dProps[]={};				String sProps[]={};
			Map mapTsl;	
			
			// add property
			sProps.append(sProductCode);
			// on insert check the properties
			if (dLengthOverall <= dLengthBend)
			{ 
				dLengthOverall.set(dLengthBend + dEps);
			}
			dProps.append(dLengthOverall);
			dProps.append(dLengthBend);
			
			// append beam
			gbsTsl.append(bm);
			// create tsl
			tslNew.dbCreate(scriptName() , vecXTsl ,vecYTsl,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);
			
		}//next i
	
		eraseInstance();
		return;
	}
	
// end on insert	__________________//endregion


//region some validation
	
	if (_Beam.length() == 0)
	{ 
		reportMessage(TN("|no valid beam found|"));
		eraseInstance();
		return;
	}
	
//End some validation//endregion 


//region property validation at the beginning
	
	if (_kNameLastChangedProp == sLengthBendName)
	{ 
		if (dLengthBend <= 0)
		{ 
			dLengthBend.set(dEps);
		}
	}
	if (_kNameLastChangedProp == sLengthOverallName)
	{ 
		if (dLengthOverall <= dLengthBend)
		{ 
			dLengthOverall.set(dLengthBend+dEps);
		}
	}

//End property validation at the beginning//endregion 

if (_Beam.length() == 0)
{ 
	reportMessage(TN("|no beam|"));
	eraseInstance();
	return;
}
Beam bm = _Beam[0];

if ( ! bm.bIsValid())
{ 
	reportMessage(TN("|no valid beam|"));
	eraseInstance();
	return;
}

Point3d ptCen = bm.ptCen();
Vector3d vecX = bm.vecX();
Vector3d vecY = bm.vecY();
Vector3d vecZ = bm.vecZ();

// element where beam is attached
Element el = bm.element();
if ( ! el.bIsValid())
{ 
	reportMessage(TN("|beam not belonging to an element|"));
	eraseInstance();
	return;
}

Point3d ptOrg = el.ptOrg();
Vector3d vecXel = el.vecX();
Vector3d vecYel = el.vecY();
Vector3d vecZel = el.vecZ();


//region plane where the strap will be attached
	
	Vector3d vecPlane = bm.vecD(vecZ);
	if (vecPlane.dotProduct(vecZ) > 0)
	{ 
		// vecPlane in the opposite direction of vecZ
		vecPlane *= -1;
	}
	
	Point3d ptPlaneOut = ptCen + vecPlane * .5*bm.dD(vecPlane);
	Point3d ptPlaneIn = ptCen - vecPlane * .5*bm.dD(vecPlane);
	
//End plane where the strap will be attached//endregion 
	
//region assign
	
	// Z general item
	_ThisInst.assignToElementGroup(el, true, 0, 'Z');


//End assign//endregion 
	
//region selected product code
	
	int iSelectedProduct = sProductCodes.find(sProductCode);
	
//End selected product code//endregion 	

//region create part
	
	// plane on the outside face
	Plane pnOut(ptPlaneOut, vecPlane);
	Plane pnIn(ptPlaneIn, vecPlane);
	
	Point3d ptFB = ptCen;
	// project at plane
	ptFB = pnOut.closestPointTo(ptFB);
	
	ptFB += -vecYel * .5 * bm.solidLength();
	ptFB.vis(1);
	
	_Pt0 = ptFB;
	
		
	// direction vectors of the strap
	// -vecZel
	Vector3d vecXFB = vecPlane;
	Vector3d vecYFB = vecXel;
	Vector3d vecZFB = vecXFB.crossProduct(vecYFB);
	
	// part at the bottom
	vecXFB.vis(ptFB);
	vecYFB.vis(ptFB);
	vecZFB.vis(ptFB);
	
	Body bd (ptFB, vecXFB, vecYFB, vecZFB,
		 dLengthBend, dWidths[iSelectedProduct], dThicknesses[iSelectedProduct],
			1, 0, -1);
	
	bd.vis(1);
	
	// vertical part at the stud
	Vector3d vecXFB1 = vecZFB;
	Vector3d vecYFB1 = vecYFB;
	Vector3d vecZFB1 = - vecXFB;
	
	if ((dLengthOverall - dLengthBend) > 0)
	{ 
		Body bd1 (ptFB, vecXFB1, vecYFB1, vecZFB1,
		 	(dLengthOverall-dLengthBend), dWidths[iSelectedProduct], dThicknesses[iSelectedProduct],
				-1, 0, -1);
	
		bd1.vis(2);
		bd.addPart(bd1);
	}
	
	
	Plane pnMirror(ptCen, vecPlane);
	CoordSys csMirror;
	csMirror.setToMirroring(pnMirror);
	
	Body bd2 = bd;
	bd2.transformBy(csMirror);
	bd2.vis(1);
	
	bd.addPart(bd2);
	
	Display dp(7);
	dp.draw(bd);
	
//End create part//endregion 
	
	
//region hardware export
	
	// collect existing hardware
		HardWrComp hwcs[] = _ThisInst.hardWrComps();
		
	// remove any tsl repType: the assumption is that any hardware component of type _kRTTsl has been attached by this instance
		for (int i=hwcs.length()-1; i>=0 ; i--) 
			if (hwcs[i].repType() == _kRTTsl)
				hwcs.removeAt(i); 
		
	// declare the groupname of the hardware components
		String sHWGroupName;
		// set group name
		{ 
		// element
			// try to catch the element from the parent entity
			Element elHW =bm.element(); 
			// check if the parent entity is an element
			if (!elHW.bIsValid())
				elHW = (Element)bm;
			if (elHW.bIsValid()) 
				sHWGroupName=elHW.elementGroup().name();
		// loose
			else
			{
				Group groups[] = _ThisInst.groups();
				if (groups.length() > 0)
					sHWGroupName = groups[0].name();
			}
		}
		
	// add main componnent
		{ 
			
			String sType = sProductCode;
			
			HardWrComp hwc(sType, 2); // the articleNumber and the quantity is mandatory
			
			String sManufacturer = "Simpson-Strong-Tie";
			hwc.setManufacturer(sManufacturer);
			
			hwc.setModel(sProductCode);
	//		hwc.setName(sHWName);
	//		hwc.setDescription(sHWDescription);
			String sMaterial = sMaterials[iSelectedProduct];
			hwc.setMaterial(sMaterial);
	//		hwc.setNotes(sHWNotes);
			
			hwc.setGroup(sHWGroupName);
			hwc.setLinkedEntity(bm);	
			hwc.setCategory(T("|Connector|"));
			hwc.setRepType(_kRTTsl); // the repType is used to distinguish between predefined and custom components
			
			hwc.setDScaleX(dLengthOverall);
			hwc.setDScaleY(dWidths[iSelectedProduct]);
			hwc.setDScaleZ(dThicknesses[iSelectedProduct]);
		// uncomment to specify area, volume or weight
			
		// apppend component to the list of components
			hwcs.append(hwc);
		}
		
	// nails 6No. Phi3.35x50 mm or 4No Phi3.35x50 mm
		{ 
			String sType = "nails";
			HardWrComp hwc(sType, 12); // the articleNumber and the quantity is mandatory

//			
			String sManufacturer = "Cullen";
			hwc.setManufacturer(sManufacturer);
//			
//	//		hwc.setModel(sProductCode);
//	//		hwc.setName(sHWName);
//	//		hwc.setDescription(sHWDescription);
//			String sMaterial = "Stainless Steel";
//			hwc.setMaterial(sMaterial);
//	//		hwc.setNotes(sHWNotes);
//			
			hwc.setGroup(sHWGroupName);
			hwc.setLinkedEntity(bm);
			hwc.setCategory(T("|Connector|"));
			hwc.setRepType(_kRTTsl); // the repType is used to distinguish between predefined and custom components
//			
//			hwc.setDScaleX(U(50));
//			// diameter
			hwc.setDScaleY(U(3.35));
//	//		hwc.setDScaleZ(dThickness);
//		// uncomment to specify area, volume or weight
//		//	hwc.setDAngleA(dHWArea);
//		//	hwc.setDAngleB(dHWVolume);
//		//	hwc.setDAngleG(dHWWeight);
//			
		// apppend component to the list of components
			hwcs.append(hwc);
		}
	// Fischer FAZ II 8/30 Anchor 
		{ 
			String sType = "Fischer FAZ II 8/30 Anchor";
			HardWrComp hwc(sType, 2); // the articleNumber and the quantity is mandatory

//			String sManufacturer = "Cullen";
//			hwc.setManufacturer(sManufacturer);
//			
//	//		hwc.setModel(sProductCode);
//	//		hwc.setName(sHWName);
//	//		hwc.setDescription(sHWDescription);
//			String sMaterial = "Stainless Steel";
//			hwc.setMaterial(sMaterial);
//	//		hwc.setNotes(sHWNotes);
//			
			hwc.setGroup(sHWGroupName);
			hwc.setLinkedEntity(bm);
			hwc.setCategory(T("|Connector|"));
			hwc.setRepType(_kRTTsl); // the repType is used to distinguish between predefined and custom components
//			
//			hwc.setDScaleX(U(50));
//			// diameter
//			hwc.setDScaleY(U(3.35));
//	//		hwc.setDScaleZ(dThickness);
//		// uncomment to specify area, volume or weight
//		//	hwc.setDAngleA(dHWArea);
//		//	hwc.setDAngleB(dHWVolume);
//		//	hwc.setDAngleG(dHWWeight);
//			
		// apppend component to the list of components
			hwcs.append(hwc);
		}
	
	// 80x40x10 Washer
		{ 
			String sType = "80x40x10mm Washer";
			HardWrComp hwc(sType, 2); // the articleNumber and the quantity is mandatory
			
			hwc.setGroup(sHWGroupName);
			hwc.setLinkedEntity(bm);
			hwc.setCategory(T("|Connector|"));
			hwc.setRepType(_kRTTsl); // the repType is used to distinguish between predefined and custom components
			
			hwcs.append(hwc);
			
		}
		
	// make sure the hardware is updated
		if (_bOnDbCreated)
			setExecutionLoops(2);
		
		_ThisInst.setHardWrComps(hwcs);	
			
//End hardware export//endregion
#End
#BeginThumbnail

#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End