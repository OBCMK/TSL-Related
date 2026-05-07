#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
04.06.2010  -  version 1.1
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// -
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.01" date="04.06.2010"></version>

/// <history>
/// 1.00 - 26.04.2010 - 	Pilot version
/// 1,01 - 04.06.2010 -	Solve issues under and above openings
/// </history>

// 0 = default
// 1 = recalc
int executeMode = 0;

// properties
int arNDistributionZone[] = {1,2,3,4,5,6,7,8,9,10};
PropInt nDistrZone(0, arNDistributionZone, T("|Distribution zone|"));

PropDouble dPreferredSpacing(0, U(406), T("|Preferred center spacing|"));

String arSTrigger[] = {
	T("|Redistribute|")
};
for( int i=0;i<arSTrigger.length();i++ )
	addRecalcTrigger(_kContext, arSTrigger[i] );

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance(); return;}
	
	showDialog();
	PrEntity ssE(T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();

		String strScriptName = "VB-WallDistribution"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Element lstElements[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		mapTsl.setInt("ExecuteMode",1);
		setCatalogFromPropValues("MasterToSatellite");
			
		for( int e=0;e<arSelectedElement.length();e++ ){
			Element el = arSelectedElement[e];
		
			lstElements[0] = el;
				
			// remove previously inserted tsls
			TslInst arTsl[] = el.tslInst();
			for( int i=0;i<arTsl.length();i++ ){
				TslInst tsl = arTsl[i];
				if( tsl.scriptName() == strScriptName ){
					tsl.dbErase();
				}
			}
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

if( _Map.hasInt("ExecuteMode") ){
	executeMode = _Map.getInt("ExecuteMode");
	_Map.removeAt("ExecuteMode", true);
}

if( _bOnElementConstructed )
	executeMode = 1;

// recalculate
if( _kExecuteKey == arSTrigger[0] )
	executeMode = 1;
	
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

int nDistributionZone = nDistrZone;
if( nDistributionZone > 5 )
	nDistributionZone = 5 - nDistributionZone;

Element el = _Element[0];
//Coordinate system
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

// set width and height, if value == 0 take default element beamsize
double dWStud = el.dBeamHeight();
double dHStud = el.dBeamWidth();

// create symbol
// display
Display dpSymbol(7);
// points
Point3d ptSymbol = ptEl + vzEl * dHStud;
Point3d ptBL = ptSymbol - vxEl * .25 * dWStud - vzEl * .25 * dHStud;
Point3d ptBR = ptBL + vxEl * .5 * dWStud;
Point3d ptTR = ptBR - vzEl * .5 * dHStud;
Point3d ptTL = ptBL - vzEl * .5 * dHStud;
// line segs
LineSeg lnSeg1(ptBL, ptTR);
LineSeg lnSeg2(ptTL, ptBR);
// pline
PLine plSymbol(vyEl);
plSymbol.createRectangle(lnSeg1, vxEl, -vzEl);
// draw symbol
dpSymbol.draw(plSymbol);
dpSymbol.draw(LineSeg(ptTL, ptTL + .1 * (vxEl * dWStud + vzEl * dHStud)));
dpSymbol.draw(LineSeg(ptBR, ptBR - .1 * (vxEl * dWStud + vzEl * dHStud)));
dpSymbol.draw(LineSeg(ptTR, ptTR - .1 * (vxEl * dWStud - vzEl * dHStud)));
dpSymbol.draw(LineSeg(ptBL, ptBL + .1 * (vxEl * dWStud - vzEl * dHStud)));

LineSeg lnSegArrowLeft((ptTL + ptBL)/2 - vxEl * .25 * dWStud, (ptTL + ptBL)/2 - vxEl * 1.25 * dWStud);
PLine plArrowHeadLeft(vyEl);
plArrowHeadLeft.addVertex((ptTL + ptBL)/2 - vxEl * dWStud - vzEl * .25 * dWStud);
plArrowHeadLeft.addVertex((ptTL + ptBL)/2 - vxEl * 1.25 * dWStud);
plArrowHeadLeft.addVertex((ptTL + ptBL)/2 - vxEl * dWStud + vzEl * .25 * dWStud);
dpSymbol.draw(lnSegArrowLeft);
dpSymbol.draw(plArrowHeadLeft);

LineSeg lnSegArrowRight((ptTR + ptBR)/2 + vxEl * .25 * dWStud, (ptTR + ptBR)/2 + vxEl * 1.25 * dWStud);
PLine plArrowHeadRight(vyEl);
plArrowHeadRight.addVertex((ptTR + ptBR)/2 + vxEl * dWStud - vzEl * .25 * dWStud);
plArrowHeadRight.addVertex((ptTR + ptBR)/2 + vxEl * 1.25 * dWStud);
plArrowHeadRight.addVertex((ptTR + ptBR)/2 + vxEl * dWStud + vzEl * .25 * dWStud);
dpSymbol.draw(lnSegArrowRight);
dpSymbol.draw(plArrowHeadRight);

dpSymbol.textHeight(.15 * dWStud);
dpSymbol.draw(dHStud+"x"+dWStud, ptSymbol - vzEl * .5 * dHStud, -vzEl, -vxEl, 0, 0);

// recalc
if( executeMode == 1 ){
	Sheet arSh[] = el.sheet(nDistributionZone);
	
	Beam arBmAll[] = el.beam();
	Beam arBm[0];
	for( int i=0;i<arBmAll.length();i++ ){
		Beam bm = arBmAll[i];
		if( bm.vecZ().isParallelTo(vxEl) )
				continue;
		arBm.append(bm);
	}
	
	int arNTypeJack[] = {
		_kSFJackOverOpening,
		_kSFJackUnderOpening
	};

	for( int i=0;i<arSh.length();i++ ){
		Sheet sh = arSh[i];
		PlaneProfile ppSh = sh.profShape();
		LineSeg lnSegMinMax = ppSh.extentInDir(vxEl);
		Point3d ptShStart = lnSegMinMax.ptStart();
		Point3d ptShEnd = lnSegMinMax.ptEnd();
		
		PlaneProfile ppShCopy = ppSh;
		ppShCopy.shrink(-U(250));
		Beam arBmBehindThisSheet[0];
		for( int j=0;j<arBm.length();j++ ){
			Beam bm = arBm[j];
			PlaneProfile ppBm = bm.envelopeBody().extractContactFaceInPlane(Plane(ptEl, vzEl),U(100));
			if( ppBm.intersectWith(ppShCopy) )
				arBmBehindThisSheet.append(bm);
		}

		Beam arBmVerticalSorted[] = vxEl.filterBeamsPerpendicularSort(arBmBehindThisSheet);

		Beam bmStart;
		int nIndexBmStart = -1;
		double dDist = 99999999;
		for( int j=0;j<arBmVerticalSorted.length();j++ ){
			Beam bm = arBmVerticalSorted[j];
			double dThisDist = abs(vxEl.dotProduct(bm.ptCen() - ptShStart));
			if( dThisDist > dDist ){
				break;
			}
			
			dDist = dThisDist;
			bmStart = bm;
			nIndexBmStart = j;
		}
		if( !bmStart.bIsValid() )
			continue;
		Beam bmEnd;
		int nIndexBmEnd = -1;
		dDist = 99999999;
		for( int j=(arBmVerticalSorted.length() - 1);j>0;j-- ){
			Beam bm = arBmVerticalSorted[j];
			double dThisDist = abs(vxEl.dotProduct(bm.ptCen() - ptShEnd));
			if( dThisDist > dDist ){
				break;
			}
			
			dDist = dThisDist;
			bmEnd = bm;
			nIndexBmEnd = j;
			
		}
		if( !bmEnd.bIsValid() )
			continue;
		
		Point3d ptStud = bmStart.ptCen();
		for( int j=(nIndexBmStart +1);j<nIndexBmEnd;j++ ){
			Beam bm = arBmVerticalSorted[j];
			double dDistToBeam = vxEl.dotProduct(bm.ptCen() - ptStud);
			
			int bMoveThisBeam = true;
			int bCopyThisBeam = false;
			
			ptStud += vxEl * dPreferredSpacing;
			
			if( dDistToBeam < dPreferredSpacing ){
				if( (bm.module() != "" && arNTypeJack.find(bm.type()) == -1) || j == nIndexBmEnd ){
					ptStud = bm.ptCen();
					continue;
				}
				else{
					for( int k=j+1;k<nIndexBmEnd;k++ ){
						Beam bmNext = arBmVerticalSorted[k];
						double dDistToNextBeam = vxEl.dotProduct(bmNext.ptCen() - ptStud);
						if( dDistToNextBeam < 0 ){
							if( bmNext.module() != "" && arNTypeJack.find(bmNext.type()) == -1 ){
								ptStud = bmNext.ptCen();
								bMoveThisBeam = false;
								bm.dbErase();
							}
							else{
								bmNext.dbErase();
							}
							j++;
							break;
						}
						else{						
							break;
						}	
					}		
				}
			}
			else if( abs(dDistToBeam - dPreferredSpacing) < U(0.5) ){
				continue;
			}
			else{
				bCopyThisBeam = true;
				bMoveThisBeam = false;
			}
			
			if( bCopyThisBeam ){
				Beam bmNew = bm.dbCopy();
				bmNew.transformBy(vxEl * vxEl.dotProduct(ptStud - bm.ptCen()));
				j--;
			}
			
			if( bMoveThisBeam ){
				bm.transformBy(vxEl * vxEl.dotProduct(ptStud - bm.ptCen()));
			}
		}
	}
}

// go to default mode
executeMode = 0;
#End
#BeginThumbnail

#End
