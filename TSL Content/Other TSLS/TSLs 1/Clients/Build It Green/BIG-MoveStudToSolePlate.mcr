#Version 7
#BeginDescription










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 051027
* Change:  First revision
*
* Revised: Anno Sportel 051101
* Change: Change vector direction of cut at the top of the element.
*               Filter angled topplates
*
* Revised: Anno Sportel 051129
* Change: Add PanelTopPlate to list of top plates
*
*/
Unit(1,"mm");
double dEps = U(0.1);

//------------------------------------------------------------------------------------------------------------------------
//                                                                 Properties

String arSYesNo[] = {T("Yes"),T("No")};
int arNTrueFalse[] = {TRUE, FALSE};

PropString sMoveStudToSP(0, arSYesNo, T("Move stud to sole plate"),0);
int nMoveStudToSP = arNTrueFalse[arSYesNo.find(sMoveStudToSP,0)];

PropString sExtendStudAboveTP(1, arSYesNo, T("Extend stud above top plate"),1);
int nExtendStudAboveTP = arNTrueFalse[arSYesNo.find(sExtendStudAboveTP,1)];
PropDouble dExtendAboveTP(0,U(100), T("Extend with (start at end of stud)"));


//------------------------------------------------------------------------------------------------------------------------
//                                                                    Insert

if( _bOnInsert ){
	PrEntity ssE(T("Select a set of beams"));
	if( ssE.go() ){
		_Beam.append(ssE.beamSet());
	}
	
	showDialog();
	return;
}

if( _Beam.length() == 0 ){
	eraseInstance();
	return;
}

//------------------------------------------------------------------------------------------------------------------------
//                                       Stretch bm to soleplate and extend above toppplate   

String sName = "BIG-Cut";
Vector3d vUcsX(1,0,0);	
Vector3d vUcsY(0,1,0);
GenBeam arGenBm[0];
Element arEl[0];
Point3d arPt[0];
int arPropInt[0];
double arPropDouble[0];
String arPropString[0];

for( int b=0;b<_Beam.length();b++ ){
	Beam bm = _Beam[b];
	
	Element el = bm.element();
	
	if( bm.vecX().isParallelTo(el.vecX()) )continue;
	
	Beam arBm[] = el.beam();
	
	String arSBmName[] = {
		"Sole Plate"
	};
	Beam arBmSP[0];
	
	int arNBmTypeBP[] = {
		_kSFBottomPlate,
		_kPanelBottomPlate
	};
	Beam arBmBP[0];

	int arNBmTypeTP[] = {
		_kPanelTopPlate,
		_kSFTopPlate,
		_kTopPlate,
		_kPanelTopPlate
	};
	Beam arBmTP[0];
	
	for( int i=0;i<arBm.length();i++ ){
		if( arSBmName.find(arBm[i].name()) != -1 ){
			arBmSP.append(arBm[i]);
		}
		if( arNBmTypeBP.find(arBm[i].type()) != -1 ){
			arBmBP.append(arBm[i]);
		}
		if( arNBmTypeTP.find(arBm[i].type()) != -1 ){
			arBmTP.append(arBm[i]);
		}		
	}
	
	if( nMoveStudToSP ){
		for( int i=0;i<arBmSP.length();i++ ){
			Beam bmSP = arBmSP[i];
			
			Point3d ptMin = bmSP.ptRef() + bmSP.vecX() * bmSP.dLMin();
			Point3d ptMax = bmSP.ptRef() + bmSP.vecX() * bmSP.dLMax();
			
			if( (el.vecX().dotProduct(bm.ptCen() - ptMin) * el.vecX().dotProduct(bm.ptCen() - ptMax)) < 0 ){
				bm.stretchDynamicTo(bmSP);
				
				Body bd = bm.realBody();
				for( int j=0;j<arBmBP.length();j++ ){
					Beam bmBP = arBmBP[j];bmBP.realBody().vis();
					if( bd.hasIntersection(bmBP.realBody()) ){
						Point3d ptFrom = bm.ptCen() + el.vecX() * 0.5 * bm.dD(el.vecX());
						Point3d ptTo = bm.ptCen() - el.vecX() * 0.5 * bm.dD(el.vecX());
						
						Point3d ptMinBP = bmBP.ptRef() + bmBP.vecX() * bmBP.dLMin();
						Point3d ptMaxBP = bmBP.ptRef() + bmBP.vecX() * bmBP.dLMax();
						ptFrom.vis(2);
						ptTo.vis(1);
						if( abs(el.vecX().dotProduct(ptMinBP - ptTo))<dEps || abs(el.vecX().dotProduct(ptMaxBP - ptTo))<dEps ){
							arGenBm.setLength(0);
							arGenBm.append(bmBP);
							arPt.setLength(0);
							arPt.append(ptFrom);
							TslInst tslCut;
							tslCut.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString );
							Map mapCut;
							mapCut.setVector3d("vCut", -el.vecX());
							tslCut.setMap(mapCut);					
						}
						else if( abs(el.vecX().dotProduct(ptMinBP - ptFrom))<dEps || abs(el.vecX().dotProduct(ptMaxBP - ptFrom))<dEps ){
							arGenBm.setLength(0);
							arGenBm.append(bmBP);
							arPt.setLength(0);
							arPt.append(ptTo);
							TslInst tslCut;
							tslCut.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString );
							Map mapCut;
							mapCut.setVector3d("vCut", el.vecX());
							tslCut.setMap(mapCut);					
						}
						else{
							bmBP.dbSplit( ptFrom, ptTo ); 
						}

					} 
				}
				break;
			}
		}
	}
	
	if( nExtendStudAboveTP ){
		Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();

		Point3d ptExtend = ptMax + bm.vecX() * dExtendAboveTP;
		if( el.vecY().dotProduct(ptMax - ptMin) <0 ){
			ptExtend = ptMin - bm.vecX() * dExtendAboveTP;
		}
	
		arGenBm.setLength(0);
		arGenBm.append(bm);
		arPt.setLength(0);
		arPt.append(ptExtend);
		TslInst tslCut;
		tslCut.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString );
		Map mapCut;
		mapCut.setVector3d("vCut",el.vecY());
		tslCut.setMap(mapCut);
		
		Body bd = bm.realBody();
		for( int j=0;j<arBmTP.length();j++ ){
			Beam bmTP = arBmTP[j];
			if( bd.hasIntersection(bmTP.realBody()) ){
				Point3d ptFrom = bm.ptCen() + el.vecX() * 0.5 * bm.dD(el.vecX());
				Point3d ptTo = bm.ptCen() - el.vecX() * 0.5 * bm.dD(el.vecX());
				ptFrom.vis(2);
				ptTo.vis(1);
				Point3d ptMinTP = bmTP.ptRef() + bmTP.vecX() * bmTP.dLMin();
				Point3d ptMaxTP = bmTP.ptRef() + bmTP.vecX() * bmTP.dLMax();
				if( abs(el.vecX().dotProduct(ptMinTP - ptTo))<dEps || abs(el.vecX().dotProduct(ptMaxTP - ptTo))<dEps ){
					arGenBm.setLength(0);
					arGenBm.append(bmTP);
					arPt.setLength(0);
					arPt.append(ptFrom);
					TslInst tslCut;
					tslCut.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString );
					Map mapCut;
					mapCut.setVector3d("vCut", -el.vecX());
					tslCut.setMap(mapCut);					
				}
				else if( abs(el.vecX().dotProduct(ptMinTP - ptFrom))<dEps || abs(el.vecX().dotProduct(ptMaxTP - ptFrom))<dEps ){
					arGenBm.setLength(0);
					arGenBm.append(bmTP);
					arPt.setLength(0);
					arPt.append(ptTo);
					TslInst tslCut;
					tslCut.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString );
					Map mapCut;
					mapCut.setVector3d("vCut", el.vecX());
					tslCut.setMap(mapCut);					
				}
				else{
					bmTP.dbSplit( ptTo, ptFrom ); 
				}
			} 
		}
	}
}


//------------------------------------------------------------------------------------------------------------------------
//                                                                     Erase this instance

eraseInstance();









#End
#BeginThumbnail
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
=HH`****`"BBB@`HHHH`****`"BBB@`HHHH`__]D`
`



#End
