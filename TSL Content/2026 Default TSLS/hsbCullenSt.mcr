#Version 8
#BeginDescription
version value="2.4" date="10feb20" author="marsel.nakuci@hsbcad.com" 

HSB-5437, HSB-5436 fix bug at display of text 
HSB-5437, HSB-5436 add display and text field to be displayed
HSB-5437, HSB-5436 add overhang parameter 
HSB-5437, HSB-5436 add offset value to offset it from the face of stud 
HSB-5437, HSB-5436 change name, include also bended straps 
HSB-5437 remove command definition as thre is no such 
HSB-5437 add hardware for nails 
HSB-5437 add hardware 
HSB-5437 initial
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 4
#KeyWords cullen, kingspan, strap, flat, st-st-pfs
#BeginContents
/// <History>//region
/// <version value="2.4" date="10feb20" author="marsel.nakuci@hsbcad.com"> HSB-5437, HSB-5436 fix bug at display of text </version>
/// <version value="2.3" date="07feb20" author="marsel.nakuci@hsbcad.com"> HSB-5437, HSB-5436 add display and text field to be displayed </version>
/// <version value="2.2" date="04feb20" author="marsel.nakuci@hsbcad.com"> HSB-5437, HSB-5436 add overhang parameter </version>
/// <version value="2.1" date="03feb20" author="marsel.nakuci@hsbcad.com"> HSB-5437, HSB-5436 add offset value to offset it from the face of stud </version>
/// <version value="2.0" date="24.10.2019" author="marsel.nakuci@hsbcad.com"> HSB-5437, HSB-5436 change name, include also bended straps </version>
/// <version value="1.3" date="23.10.2019" author="marsel.nakuci@hsbcad.com"> HSB-5437 remove command definition as there is no such </version>
/// <version value="1.2" date="23.10.2019" author="marsel.nakuci@hsbcad.com"> HSB-5437 add hardware for nails </version>
/// <version value="1.1" date="23.10.2019" author="marsel.nakuci@hsbcad.com"> HSB-5437 add hardware </version>
/// <version value="1.0" date="23.10.2019" author="marsel.nakuci@hsbcad.com"> HSB-5437 initial </version>
/// </History>

/// <insert Lang=en>
/// Select entity, select properties or catalog entry and press OK
/// select beams of the wall, TSL will be entered only to the vertical beams of the wall
/// it is positioned always on the outter side of the wall 
/// an offset property is provided to allow to offset it in case sheeting is to be put in between
/// Overhang of the strap is 225mm
/// </insert>

/// <summary Lang=en>
/// This tsl creates cullen flat straps
/// </summary>

/// commands
// command to insert a G-connection
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "hsbCullenStStPfsFlatStrap")) TSLCONTENT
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
		if (mo.bIsValid()){Map m = mo.map(); for (int i=0;i<m.length();i++) if (m.getString(i)==scriptName()){bDebug = true;break;}}
		if(bDebug)reportMessage("\n"+ scriptName() + " starting " + _ThisInst.handle());		
	}
	String sDefault =T("|_Default|");
	String sLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("|No|"), T("|Yes|")};
//end constants//endregion

//region properties
	
	String sProduct = "ST-ST-PFS-";
	String sProductCodes[0];
	// ---flat straps---
	sProductCodes.append(sProduct + "800");
	sProductCodes.append(sProduct + "1000");
	sProductCodes.append(sProduct + "1200");
	sProductCodes.append(sProduct + "1300");
	sProductCodes.append(sProduct + "2000");
	// ---bended straps---
	sProduct = "ST-PFS-";
	sProductCodes.append(sProduct + "50");
	sProductCodes.append(sProduct + "75");
	sProductCodes.append(sProduct + "100");
	// --- bended straps -M ---
	sProductCodes.append(sProduct + "50-M");
	sProductCodes.append(sProduct + "75-M");
	sProductCodes.append(sProduct + "100-M");
	// geometric values for bended straps and bended straps M
	double dX1[] ={ U(50), U(75), U(100), U(50), U(75), U(100)};
	double dX2[] ={ U(75), U(75), U(75), U(75), U(75), U(75)};
	double dY[] ={ U(721), U(716), U(711), U(521), U(516), U(511)};
	double dY1[] ={ U(346), U(346), U(346), U(140), U(140), U(140)};
	double dY2[] ={ U(375), U(370), U(365), U(375), U(370), U(365)};
	//
	double dLengths[] ={ U(800), U(1000), U(1200), U(1300), U(2000)};
	double dWidth = U(35);
	double dThickness = U(1.2);
	
	// type of strap
	String sProductCodeName=T("|Product Code|");	
	PropString sProductCode(nStringIndex++, sProductCodes, sProductCodeName);	
	sProductCode.setDescription(T("|Defines the ProductCode|"));
	sProductCode.setCategory(category);
	// add offset value to offset it from the face of the stud
	String sOffsetName=T("|Offset|");	
	PropDouble dOffset(nDoubleIndex++, U(0), sOffsetName);	
	dOffset.setDescription(T("|Defines the Offset|"));
	dOffset.setCategory(category);
	
	// overhanging
	String sOverHangName=T("|Overhang|");	
	PropDouble dOverHang(nDoubleIndex++, U(225), sOverHangName);	
	dOverHang.setDescription(T("|Defines the OverHang|"));
	dOverHang.setCategory(category);
	
	// free text to be shown
	String sTextName=T("|Text|");	
	PropString sText(nStringIndex++, "", sTextName);	
	sText.setDescription(T("|Defines the Text|"));
	sText.setCategory(category);
	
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
		
		// prompt the selection of studs where the flat strap will be attached to
		// a beam must belong to an element
		// the strap is only attached at vertical studs
		
	// prompt for beams
		Beam beams[0];
		PrEntity ssE(T("|Select beam(s)|"), Beam());
		if (ssE.go())
			beams.append(ssE.beamSet());
			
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
			sProps.append(sText);
			
			dProps.append(dOffset);
			dProps.append(dOverHang);
			// append beam
			gbsTsl.append(bm);
			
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

// overhang always 225 mm

//region plane where the strap will be attached
	
	Vector3d vecPlane = bm.vecD(vecZ);
	if (vecPlane.dotProduct(vecZ) > 0)
	{ 
		vecPlane *= -1;
	}
	Point3d ptPlane = ptCen + vecPlane * .5*bm.dD(vecPlane);
	
	Plane pn(ptPlane, vecPlane);
	
//End plane where the strap will be attached//endregion 
	
//region selected product code
	
	int iSelectedProduct = sProductCodes.find(sProductCode);
	
//End selected product code//endregion 	
	

	if (iSelectedProduct < 5)
	{ 
		// selected one of first 5,
		// its a flat strap
		//region create strap part		
		double dLength = dLengths[iSelectedProduct];
		
		Point3d ptStrap = ptCen;
		// project at plane
		ptStrap = pn.closestPointTo(ptStrap);
		
		ptStrap += -vecYel * .5 * bm.solidLength();
//		ptStrap += vecYel * (.5 * dLength - U(225));
		ptStrap += vecYel * (.5 * dLength - dOverHang);
		
		ptStrap.vis(1);
		// direction vectors of the strap
		Vector3d vecXStrap = vecYel;
		Vector3d vecYStrap = vecXel;
		Vector3d vecZStrap = -vecZel;
		
		vecXStrap.vis(ptStrap);
		vecYStrap.vis(ptStrap);
		vecZStrap.vis(ptStrap);
		
		// change with the offset value
		ptStrap += vecZStrap * dOffset;
		
		Body bd(ptStrap, vecXStrap, vecYStrap, vecZStrap,
						dLength, dWidth, dThickness,
						0, 0, 1);
		
		bd.vis(3);
		Display dp(7);
		dp.draw(bd);
		_Pt0 = ptStrap;
		//End create strap part//endregion 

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
				String sType = "ST-ST-PFS";
				HardWrComp hwc(sType, 1); // the articleNumber and the quantity is mandatory
				
				String sManufacturer = "Cullen";
				hwc.setManufacturer(sManufacturer);
				
				hwc.setModel(sProductCode);
		//		hwc.setName(sHWName);
		//		hwc.setDescription(sHWDescription);
				String sMaterial = "Austenitic Stainless Steel";
				hwc.setMaterial(sMaterial);
		//		hwc.setNotes(sHWNotes);
				
				hwc.setGroup(sHWGroupName);
				hwc.setLinkedEntity(bm);	
				hwc.setCategory(T("|Connector|"));
				hwc.setRepType(_kRTTsl); // the repType is used to distinguish between predefined and custom components
				
				hwc.setDScaleX(dLength);
				hwc.setDScaleY(dWidth);
				hwc.setDScaleZ(dThickness);
			// uncomment to specify area, volume or weight
			//	hwc.setDAngleA(dHWArea);
			//	hwc.setDAngleB(dHWVolume);
			//	hwc.setDAngleG(dHWWeight);
				
			// apppend component to the list of components
				hwcs.append(hwc);
			}
			
		// nails 12No. Phi3.35x50 mm
			{ 
				String sType = "nails";
				HardWrComp hwc(sType, 12); // the articleNumber and the quantity is mandatory
				
				String sManufacturer = "Cullen";
				hwc.setManufacturer(sManufacturer);
				
		//		hwc.setModel(sProductCode);
		//		hwc.setName(sHWName);
		//		hwc.setDescription(sHWDescription);
				String sMaterial = "Stainless Steel";
				hwc.setMaterial(sMaterial);
		//		hwc.setNotes(sHWNotes);
				
				hwc.setGroup(sHWGroupName);
				hwc.setLinkedEntity(bm);	
				hwc.setCategory(T("|Connector|"));
				hwc.setRepType(_kRTTsl); // the repType is used to distinguish between predefined and custom components
				
				hwc.setDScaleX(U(50));
				// diameter
				hwc.setDScaleY(U(3.35));
		//		hwc.setDScaleZ(dThickness);
			// uncomment to specify area, volume or weight
			//	hwc.setDAngleA(dHWArea);
			//	hwc.setDAngleB(dHWVolume);
			//	hwc.setDAngleG(dHWWeight);
				
			// apppend component to the list of components
				hwcs.append(hwc);
			}
			
		// make sure the hardware is updated
			if (_bOnDbCreated)
				setExecutionLoops(2);
			
			_ThisInst.setHardWrComps(hwcs);	
			
		//End hardware export//endregion 
	}
	else if (iSelectedProduct >= 5)
	{ 
		// ST-PFS / ST-PFS-M is selected
		// bended strap
		//region create strap part
		Point3d ptStrap = ptCen;
		// project at plane
		ptStrap = pn.closestPointTo(ptStrap);
		
		double _dY1 = dY1[iSelectedProduct - 5];
		double _dY2 = dY2[iSelectedProduct - 5];
		double _dX1 = dX1[iSelectedProduct - 5];
		double _dX2 = dX2[iSelectedProduct - 5];
		
		ptStrap += -vecYel * .5 * bm.solidLength();
//		ptStrap += vecYel * ( _dY1 + _dY2 - U(225) - .5 * _dY1);
		ptStrap += vecYel * ( _dY1 + _dY2 - dOverHang - .5 * _dY1);
		
		ptStrap.vis(1);
		// direction vectors of the strap
		Vector3d vecXStrap = vecYel;
		Vector3d vecYStrap = vecXel;
		Vector3d vecZStrap = -vecZel;
		
		vecXStrap.vis(ptStrap);
		vecYStrap.vis(ptStrap);
		vecZStrap.vis(ptStrap);
		
		// part at Y1 range
		Body bd(ptStrap, vecXStrap, vecYStrap, vecZStrap,
						_dY1, dWidth, dThickness,
						0, 0, 1);
		bd.vis(3);
		Display dp(7);
		_Pt0 = ptStrap;
		// bended part
		Point3d ptStrap1 = ptStrap -vecYel * (.5 * _dY1+.5*_dY2)+vecZStrap*.5*_dX1;
		ptStrap1.vis(2);
		
		// 
		Vector3d vecXStrap1 = vecXStrap-vecZStrap*(_dX1/_dY2);
		vecXStrap1.normalize();
		Vector3d vecYStrap1 = vecXel;
		Vector3d vecZStrap1 = vecXStrap1.crossProduct(vecYStrap1);
		vecXStrap1.vis(ptStrap1);
		vecYStrap1.vis(ptStrap1);
		vecZStrap1.vis(ptStrap1);
		
		// part at Y1 range
		double dLength1 = _dX1 * _dX1 + _dY2 * _dY2;
		dLength1 = sqrt(dLength1);
		Body bd1(ptStrap1, vecXStrap1, vecYStrap1, vecZStrap1,
						dLength1, dWidth, dThickness,
						0, 0, 1);
		bd1.vis(3);
		
		bd.addPart(bd1);
		
		// last part horizontal
		Point3d ptStrap2 = ptStrap - vecYel * (.5 * _dY1 + _dY2) + vecZStrap * (_dX1 + .5 * _dX2);
		ptStrap2.vis(2);
		
		Vector3d vecXStrap2 = vecZStrap;
		Vector3d vecYStrap2 = vecYStrap;
		Vector3d vecZStrap2 = vecXStrap2.crossProduct(vecYStrap2);
		vecXStrap2.vis(ptStrap2);
		vecYStrap2.vis(ptStrap2);
		vecZStrap2.vis(ptStrap2);
		
		Body bd2(ptStrap2, vecXStrap2, vecYStrap2, vecZStrap2,
						_dX2, dWidth, dThickness,
						0, 0, -1);
		bd2.vis(3);
		bd.addPart(bd2);
		dp.draw(bd);
		//End create strap part//endregion 
		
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
				String sType = "ST-PFS";
				if (iSelectedProduct > 7)
				{ 
					sType = "ST-PFS-M";
				}
				
				HardWrComp hwc(sType, 1); // the articleNumber and the quantity is mandatory
				
				String sManufacturer = "Cullen";
				hwc.setManufacturer(sManufacturer);
				
				hwc.setModel(sProductCode);
		//		hwc.setName(sHWName);
		//		hwc.setDescription(sHWDescription);
				String sMaterial = "Austenitic Stainless Steel";
				hwc.setMaterial(sMaterial);
		//		hwc.setNotes(sHWNotes);
				
				hwc.setGroup(sHWGroupName);
				hwc.setLinkedEntity(bm);	
				hwc.setCategory(T("|Connector|"));
				hwc.setRepType(_kRTTsl); // the repType is used to distinguish between predefined and custom components
				
				hwc.setDScaleX(_dY1 + _dY2);
				hwc.setDScaleY(dWidth);
				hwc.setDScaleZ(dThickness);
			// uncomment to specify area, volume or weight
				
			// apppend component to the list of components
				hwcs.append(hwc);
			}
			
		// nails 6No. Phi3.35x50 mm or 4No Phi3.35x50 mm
			{ 
				String sType = "nails";
				HardWrComp hwc(sType, 6); // the articleNumber and the quantity is mandatory
				if (iSelectedProduct > 7)
				{ 
					hwc.setQuantity(4);
				}
				
				String sManufacturer = "Cullen";
				hwc.setManufacturer(sManufacturer);
				
		//		hwc.setModel(sProductCode);
		//		hwc.setName(sHWName);
		//		hwc.setDescription(sHWDescription);
				String sMaterial = "Stainless Steel";
				hwc.setMaterial(sMaterial);
		//		hwc.setNotes(sHWNotes);
				
				hwc.setGroup(sHWGroupName);
				hwc.setLinkedEntity(bm);	
				hwc.setCategory(T("|Connector|"));
				hwc.setRepType(_kRTTsl); // the repType is used to distinguish between predefined and custom components
				
				hwc.setDScaleX(U(50));
				// diameter
				hwc.setDScaleY(U(3.35));
		//		hwc.setDScaleZ(dThickness);
			// uncomment to specify area, volume or weight
			//	hwc.setDAngleA(dHWArea);
			//	hwc.setDAngleB(dHWVolume);
			//	hwc.setDAngleG(dHWWeight);
				
			// apppend component to the list of components
				hwcs.append(hwc);
			}
			
		// make sure the hardware is updated
			if (_bOnDbCreated)
				setExecutionLoops(2);
			
			_ThisInst.setHardWrComps(hwcs);	
			
		//End hardware export//endregion 
		
	}

//region add text display
	//	Display dpPlan(1);
	//	dpPlan.draw("AS", _Pt0, vecXel, vecZel, 0, 0, _kDeviceX);
	//	dpPlan.addViewDirection(vecYel);
	
		Display dpModel(1);
		if(sText=="")
		{
			dpModel.draw("AS-" + sProductCode, _Pt0, vecXel, vecYel, 0, 0, _kDeviceX);
		}
		else
		{ 
			dpModel.draw(sText, _Pt0, vecXel, vecYel, 0, 0, _kDeviceX);
		}
	//	dpModel.addHideDirection(vecYel);
	//End add text display//endregion 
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