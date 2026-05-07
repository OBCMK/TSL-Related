#Version 7
#BeginDescription




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2006 by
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
* Revised: Anno Sportel 060113 (v1.01)
* Change:  First revision
*
*/

//script uses millimeters
Unit(1,"mm");

double dAngleMax = 55;
double dDistCorner = U(100);

//Insert
if( _bOnInsert ){
	if( insertCycleCount() >1 ){eraseInstance(); return;}
	
	PrEntity ssE(T("Selecteer een set van elementen"),Element());
	Element arEl[0];
  	if( ssE.go() ){
		arEl = ssE.elementSet();
		for( int i = 0; i < arEl.length(); i++ ){
			if( !arEl[i].bIsKindOf(ERoofPlane()) ){
				_Element.append(arEl[i]);
			}
		}
	}
		
	return;
}

//check number of elements
if(_Element.length()==0){ eraseInstance(); return; }

//Create-TSL parameters
String sScriptName;
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	_Pt0 = el.ptOrg();
	Beam arBm[] = el.beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		if( bm.dW() <U(60) && bm.dH() <U(60) )continue;
		
		if( _bOnDebug ){
			Display dp(-1);
			dp.draw(Body(bm.realBody()));
		}
		//Angle on positive side.
		String sCutP = arBm[i].strCutP() + ">";
		String sAngleP = sCutP.token(1,">");
		double dAngleP = sAngleP.atof();
		int bAngleP = (abs(dAngleP) > dAngleMax);
		
		//Angle on negative side.
		String sCutN = arBm[i].strCutN() + ">";
		String sAngleN = sCutN.token(1,">");
		double dAngleN = sAngleN.atof();
		int bAngleN = (abs(dAngleN) > dAngleMax);

		if( bAngleN || bAngleP ){
			Line ln(bm.ptCen(), bm.vecX());
			
			Beam arBmT[] = bm.filterBeamsTConnection( arBm, U(0.1), TRUE );
			for( int j=0;j<arBmT.length();j++ ){
				Beam bmT = arBmT[j];
				
				lstBeams.setLength(0);
				lstBeams.append(bm);
				lstBeams.append(bmT);
				
				Point3d ptMin = bmT.ptRef() + bmT.vecX() * bmT.dLMin();
				Point3d ptMax = bmT.ptRef() + bmT.vecX() * bmT.dLMax();
				
				Point3d ptIntersect = ln.intersect(Plane(bmT.ptCen(), el.vecZ().crossProduct(bmT.vecX())),0);

				double dDistMin = (ptIntersect - ptMin).length();
				double dDistMax = (ptIntersect - ptMax).length();				

				if( bAngleP && bm.vecX().dotProduct(ptIntersect - bm.ptCen()) > 0 ){
					if( dDistMin < dDistCorner ){
						if( bm.vecX().dotProduct(ptMax - ptMin) > 0 ){
							//Obtuse angle
							sScriptName = "SW-CornerConnection (obtuse angle)";
						}
						else{
							//Acute angle
							sScriptName = "SW-CornerConnection (acute angle)";
						}
					}
					else if( dDistMax < dDistCorner ){
						if( bm.vecX().dotProduct(ptMax - ptMin) < 0 ){
							//Obtuse angle
							sScriptName = "SW-CornerConnection (obtuse angle)";
						}
						else{
							//Acute angle
							sScriptName = "SW-CornerConnection (acute angle)";
						}
					}
					else{
						//T-Connection
						sScriptName = "SW-T-Connection";
					}
				}
				else if( bAngleN && bm.vecX().dotProduct(ptIntersect - bm.ptCen()) < 0 ){
					if( dDistMin < dDistCorner ){
						if( bm.vecX().dotProduct(ptMax - ptMin) < 0 ){
							//Obtuse angled corner
							sScriptName = "SW-CornerConnection (obtuse angle)";
						}
						else{
							//Acute angled corner
							sScriptName = "SW-CornerConnection (acute angle)";
						}
					}
					else if( dDistMax < dDistCorner ){
						if( bm.vecX().dotProduct(ptMax - ptMin) > 0 ){
							//Obtuse angled corner
							sScriptName = "SW-CornerConnection (obtuse angle)";
						}
						else{
							//Acute angled corner
							sScriptName = "SW-CornerConnection (acute angle)";
						}
					}
					else{
						//T-Connection
						sScriptName = "SW-T-Connection";
					}
				}
				else{
					//Skip this bmT
					continue;
				}
				
				TslInst tsl;
				tsl.dbCreate( sScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); 
			}
		}
	}
}

eraseInstance();

#End
#BeginThumbnail


#End
