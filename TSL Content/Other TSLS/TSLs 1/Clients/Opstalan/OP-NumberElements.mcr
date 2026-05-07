#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
21.07.2009  -  version 1.8












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Number elements
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.08" date="21.07.2009"></version>

/// <history>
/// AS - 1.00 - 22.04.2009 - Pilot version
/// AS - 1.01 - 23.04.2009 - Assign to floorgroup
/// AS - 1.02 - 05.06.2009 - Analyze openings, set dEpsArea to U(100,"mm")
/// AS - 1.03 - 11.06.2009 - Set quantity to 0 for the same elements and to the sum of the same elements to one element
/// AS - 1.04 - 20.07.2009 - Draw floorgroup
/// AS - 1.05 - 20.07.2009 - Add mirroring
/// AS - 1.06 - 21.07.2009 - Only mirror if( bMirroredTop || (bMirroredBottom && !bAngledTop) )
/// AS - 1.07 - 21.07.2009 - Mirrored elements are numbered the same, with a postfix: sp
/// AS - 1.08 - 21.07.2009 - Quantity of mirrored elements separate from 'normal' elements
/// </history>

//Script uses mm
Unit (1,"mm");
double dEps = U(0.1);
double dEpsArea = U(100);//mm^2

//Dimension style
PropString sDimStyle(0, _DimStyles, T("Dimension style"));

//Created with an execute key?
if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	int bFloorGroupIsCurrent = FALSE;
	if( (_kCurrentGroup.namePart(1) != "") && (_kCurrentGroup.namePart(2) == "") ){
		bFloorGroupIsCurrent = TRUE;
		_Map.setString("FloorGroup", _kCurrentGroup.name());
	}
	if( !bFloorGroupIsCurrent ){
		reportWarning("\nSet floorgroup current!");
		eraseInstance();
		return;
	}
		
	//Showdialog
	if (_kExecuteKey=="")
		showDialog();

	Entity arEntRoofPlane[] = _kCurrentGroup.collectEntities(TRUE, ERoofPlane(), _kModelSpace);

	ERoofPlane arRoofPlane[0];
	String arSRoofCode[0];
	for( int i=0;i<arEntRoofPlane.length();i++ ){
		ERoofPlane roofPlane = (ERoofPlane)arEntRoofPlane[i];
		if( roofPlane.bIsValid() ){
			arRoofPlane.append(roofPlane);
			arSRoofCode.append(roofPlane.code());
		}
	}
	
	Entity arEntElRoof[] = _kCurrentGroup.collectEntities(TRUE, ElementRoof(), _kModelSpace);
	ElementRoof arElRoof[0];
	String arSElementLinkedToRoofPlane[0];

	PlaneProfile arPpEl[0];
	int arMirrored[0];
	
	for( int i=0;i<arEntElRoof.length();i++ ){
		ElementRoof elRoof = (ElementRoof)arEntElRoof[i];
		if( elRoof.bIsValid() ){
			//CoordSys
			CoordSys csEl = elRoof.coordSys();
			Vector3d vxEl = csEl.vecX();
			Vector3d vyEl = csEl.vecY();
			Point3d ptEl = csEl.ptOrg();
			Vector3d vzEl = csEl.vecZ();
			//Line to order points
			Line lnX(ptEl, vxEl);
			
			//PlaneProfile of the element
			PlaneProfile ppEl(csEl);
			PLine plEl = elRoof.plEnvelope();
			ppEl.joinRing(plEl, _kAdd);
			
			//Element width
			Point3d arPtEl[] = plEl.vertexPoints(FALSE);
						
			//ppEl = elRoof.profNetto(0);
			ppEl.vis(1);
			//Area
			double dAreaEl = ppEl.area();
			
			//Mirrored?
			int bMirrored = FALSE;
			int bMirroredBottom = FALSE;
			int bMirroredTop = FALSE;
			int bAngledBottom = FALSE;
			int bAngledTop = FALSE;
			for( int j=0;j<(arPtEl.length() - 1);j++ ){
				Point3d ptThis = arPtEl[j];
				Point3d ptNext = arPtEl[j+1];
				Vector3d vDir(ptNext - ptThis);
				vDir.normalize();
				
				double dDirX = vxEl.dotProduct(vDir);
				double dDirY = vyEl.dotProduct(vDir);
				
				if( dDirX > U(0.01) && dDirX < U(0.99) ){
					if( dDirY > U(0.01) ){//Angled bottom right
						bMirroredBottom = TRUE;
					}
					else{
						bAngledBottom = TRUE;
					}
				}
				else if( dDirX < -U(0.01) && dDirX > -U(0.99) ){//Angled top
					if( dDirY < - U(0.01) ){//Angled top left
						bMirroredTop = TRUE;
					}
					else{
						bAngledTop = TRUE;
					}
				}				
			}
			if( bMirroredTop || (bMirroredBottom && !bAngledTop) )
				bMirrored = TRUE;
			
			//Find the corresponding roofplane
			String sRoofCode = "";
			for( int j=0;j<arRoofPlane.length();j++ ){
				ERoofPlane roofPlane = arRoofPlane[j];
				//CoordSys
				CoordSys csRoofPlane = roofPlane.coordSys();
				Point3d ptRoofPlane = csRoofPlane.ptOrg();
				Vector3d vzRoofPlane = csRoofPlane.vecZ();
				
//				//Plane to project plane profiles on
//				Plane pnProject(ptRoofPlane, vzRoofPlane);
				
				//Compare this roofplane with the element
				//Vectors need to align
				if( abs(vzEl.dotProduct(vzRoofPlane) - 1) > dEps )
					continue;
				
				//Origin points must be in the same range
				if( abs(vzEl.dotProduct(ptEl - ptRoofPlane)) > U(500) )
					continue;
				
				//PlaneProfiles should match for a given percentage
				PlaneProfile ppRoofPlane(csRoofPlane);
				ppRoofPlane.joinRing(roofPlane.plEnvelope(), _kAdd);
				ppRoofPlane.vis(3);
				
				//Project planeprofiles
//				int bElProjected = ppEl.project(pnProject, vzRoofPlane, dEps);
//				int bRoofPlaneProjected = ppRoofPlane.project(pnProject, vzRoofPlane, dEps);
				
				//Intersect with ppEl
				int bHasIntersection = ppRoofPlane.intersectWith(ppEl);
				//reportNotice(TN("|RoofCode: |")+arSRoofCode[j]+"\t"+bHasIntersection+TRUE);
				
				//Must have intersection and area must be matching for at least 85%
				if( bHasIntersection && (.85 * dAreaEl < ppRoofPlane.area()) ){
					sRoofCode = arSRoofCode[j];
					break;
				}				
			}
			
			//reportNotice(TN("rfCode: ")+sRoofCode+T("\tElement: ")+elRoof.number());
			arSElementLinkedToRoofPlane.append(sRoofCode);
			arElRoof.append(elRoof);
			arPpEl.append(ppEl);
			arMirrored.append(bMirrored);
			_Element.append(elRoof);
		}
	}
	
	//Make this tsl 'The one and only!'
	Entity arEntTslInst[] = _kCurrentGroup.collectEntities(TRUE, TslInst(), _kModelSpace);
	for( int i=0;i<arEntTslInst.length();i++ ){
		TslInst tsl = (TslInst)arEntTslInst[i];
		if( !tsl.bIsValid() )continue;
		
		//check if there is already a tsl with this name. Erase that one
		if( tsl.scriptName() == "OP-NumberElements" ){
			//Erase tsl which has the same name
			tsl.dbErase();
		}
	}
	//This tsl is 'The one and only!'

	
	//Show a message with the amount of roofplanes found
	reportMessage("\n"+arRoofPlane.length()+" roofplanes found");
	//Show a message with the number of elements to number
	reportMessage("\n"+arElRoof.length()+" elements to number");
	
	//Sort the elements on roofcode
	for(int s1=1;s1<arSElementLinkedToRoofPlane.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			if( arSElementLinkedToRoofPlane[s11] < arSElementLinkedToRoofPlane[s2] ){
				arSElementLinkedToRoofPlane.swap(s2, s11);
				arElRoof.swap(s2, s11);
				arPpEl.swap(s2,s11);
				arMirrored.swap(s2,s11);
								
				s11=s2;
			}
		}
	}
	
	//CoordSys world
	CoordSys csWorld(_PtW, _XW, _YW, _ZW);	
	
	//TODO: combinations and multi-elements
	
		
	//Compare and number the elements
	String arSRoofCodeToCompare[0];
	PlaneProfile arPpElToCompare[0];
	int arNElNumber[0];
	ElementRoof arElToCompare[0];
	int arBMirroredToCompare[0];
	int arNQuantity[0];
	for( int i=0;i<arElRoof.length();i++ ){
		ElementRoof el = arElRoof[i];
		String sRoofCode = arSElementLinkedToRoofPlane[i];
		PlaneProfile ppEl = arPpEl[i];
		//Mirrored?
		int bMirrored = arMirrored[i];
		String sMirrored = "";
		
		CoordSys csEl = el.coordSys();
		Point3d ptEl = csEl.ptOrg();
		Vector3d vxEl = csEl.vecX();
		Vector3d vyEl = csEl.vecY();
		Vector3d vzEl = csEl.vecZ();
		//Line to order points
		Line lnX(ptEl, vxEl);
		
		CoordSys csToOrigin = csEl;
		csToOrigin.invert();
		
		double dElW;
		Point3d arPtElX[] = lnX.orderPoints(ppEl.getGripVertexPoints());
		dElW = vxEl.dotProduct(arPtElX[arPtElX.length() - 1] - arPtElX[0]);
		
		csToOrigin.transformBy(-_XW * .5 * dElW);
		//Mirrored..?
		if( bMirrored ){
			sMirrored = "sp";
			
			CoordSys csMirror;
			csMirror.setToMirroring(Plane(_PtW, _XW));
			csToOrigin.transformBy(csMirror);
		}
		
		//Transform ppEl to origin
		ppEl.transformBy(csToOrigin);

		int bSameElementFound = FALSE;
		String sNameAlreadySet = "";
		for( int j=0;j<arSRoofCodeToCompare.length();j++ ){
			String sRoofCodeToCompare = arSRoofCodeToCompare[j];
			PlaneProfile ppElToCompare = arPpElToCompare[j];
			int nElNumber = arNElNumber[j];
			ElementRoof elToCompare = arElToCompare[j];
			int bMirroredToCompare = arBMirroredToCompare[j];
			int nQuantity = arNQuantity[j];
			
			//Areas
			double dAreaElToCompare = ppElToCompare.area();
			double dAreaEl = ppEl.area();
			
			double dComparedArea = 0;
			//01
			PlaneProfile pp01(csWorld);
			pp01.unionWith(ppEl);
			pp01.subtractProfile(ppElToCompare);
			dComparedArea = pp01.area();
			//02
			PlaneProfile pp02(csWorld);
			pp02.unionWith(ppElToCompare);
			pp02.subtractProfile(ppEl);
			dComparedArea += pp02.area();
			
			if( sRoofCode == sRoofCodeToCompare && dComparedArea < dEpsArea && abs(dAreaElToCompare - dAreaEl) < dEpsArea ){
				bSameElementFound = TRUE;
				
				if( bMirrored != bMirroredToCompare ){
					bSameElementFound = FALSE;
					sNameAlreadySet = sRoofCode+nElNumber;
					continue;
				}
				
				el.setSubType(sRoofCode+nElNumber+sMirrored);
				el.setQuantity(0);
				nQuantity++;
				arNQuantity[j] = nQuantity;
				elToCompare.setQuantity(nQuantity);
				
				break;
			}
		}
		
		if( !bSameElementFound ){
			int nNumber;
			if( arSRoofCodeToCompare.length() != 0 ){
				if( arSRoofCodeToCompare[arSRoofCodeToCompare.length() - 1] != sRoofCode ){
					nNumber  = 1;
				}
				else{
					nNumber = arNElNumber[arNElNumber.length() - 1] + 1;
				}
			}
			else{
				nNumber = 1;
			}
			
			arSRoofCodeToCompare.append(sRoofCode);
			arPpElToCompare.append(ppEl);
			arNElNumber.append(nNumber);
			arElToCompare.append(el);
			arBMirroredToCompare.append(bMirrored);
			arNQuantity.append(1);
			el.setQuantity(1);
			if( sNameAlreadySet != "" ){
				el.setSubType(sNameAlreadySet+sMirrored);
				sNameAlreadySet = "";
			}
			else{
				el.setSubType(sRoofCode+nNumber+sMirrored);
			}

		}
	}
	
	//Select an insertion point..
	_Pt0 = getPoint(T("Select a point"));
	
	//Add time of insertion
	String sInsertionTime;
	sInsertionTime.formatTime("%B %d, %Y, %H:%M:%S");
	_Map.setString("InsertionTime", sInsertionTime);
}

//Get the floorgroup
Group grpFloor = Group();
if( _Map.hasString("FloorGroup") ){
	String sGroupName = _Map.getString("FloorGroup");
	grpFloor = Group(sGroupName);
	grpFloor.addEntity(_ThisInst, TRUE);
}
else{
	eraseInstance();
	return;
}

//Display
Display dp(-1);
dp.dimStyle(sDimStyle);

//Draw insertion time
String sInsertionTime;
sInsertionTime = _Map.getString("InsertionTime");
dp.draw(grpFloor.name(), _Pt0, _XW, _YW, 1, 4);
dp.draw(_Element.length() + " elements are last numbered at:", _Pt0, _XW, _YW, 1, 1.5);
dp.draw(sInsertionTime, _Pt0, _XW, _YW, 1, -1);







#End
#BeginThumbnail






#End
