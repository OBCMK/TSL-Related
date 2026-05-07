#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
26.01.2009  -  version 1.00

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Adds a block to an angled rafter
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.00" date="23.01.2009"></version>

/// <history>
/// AS - 1.00 - 26.01.2009 - Pilot version
/// </history>


//script uses millimeters
Unit(1,"mm");

double dAngleMax = 5;
double dDistCorner = U(100);

//beam types
int arNBmTypeRafter[] = {
	_kDakCenterJoist,
	_kDakLeftEdge,
	_kDakRightEdge
};

//Insert
if( _bOnInsert ){
	if( insertCycleCount() >1 ){eraseInstance(); return;}
	
	PrEntity ssE(T("|Select a set of elements|"),Element());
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
		
		//check if its a valid beamtype
		if( arNBmTypeRafter.find(bm.type()) == -1 )continue;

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
			
			Beam arBmT[] = bm.filterBeamsTConnection( arBm, U(0.1), TRUE );//filterBeamsCapsuleIntersect(arBm);
			for( int j=0;j<arBmT.length();j++ ){
				Beam bmT = arBmT[j];
				if( abs(abs(bmT.vecX().dotProduct(bm.vecX())) - 1) < U(.1) )continue;
				
				lstBeams.setLength(0);
				lstBeams.append(bm);
				lstBeams.append(bmT);
				
				Point3d ptMin = bmT.ptRef() + bmT.vecX() * bmT.dLMin();
				Point3d ptMax = bmT.ptRef() + bmT.vecX() * bmT.dLMax();
				
				Point3d ptIntersect = ln.intersect(Plane(bmT.ptCen(), el.vecZ().crossProduct(bmT.vecX())),0);
				ptIntersect.vis();
				double dDistMin = (ptIntersect - ptMin).length();
				double dDistMax = (ptIntersect - ptMax).length();				

				if( bAngleP && bm.vecX().dotProduct(ptIntersect - bm.ptCen()) > 0 ){
					if( dDistMin < dDistCorner ){
						if( bm.vecX().dotProduct(ptMax - ptMin) > 0 ){
							//Obtuse angle
							sScriptName = "VKP-CornerConnection (obtuse angle)";
						}
						else{
							//Acute angle
							sScriptName = "VKP-CornerConnection (acute angle)";
						}
					}
					else if( dDistMax < dDistCorner ){
						if( bm.vecX().dotProduct(ptMax - ptMin) < 0 ){
							//Obtuse angle
							sScriptName = "VKP-CornerConnection (obtuse angle)";
						}
						else{
							//Acute angle
							sScriptName = "VKP-CornerConnection (acute angle)";
						}
					}
					else{
						//T-Connection
						sScriptName = "VKP-T-Connection";
					}
				}
				else if( bAngleN && bm.vecX().dotProduct(ptIntersect - bm.ptCen()) < 0 ){
					if( dDistMin < dDistCorner ){
						if( bm.vecX().dotProduct(ptMax - ptMin) < 0 ){
							//Obtuse angled corner
							sScriptName = "VKP-CornerConnection (obtuse angle)";
						}
						else{
							//Acute angled corner
							sScriptName = "VKP-CornerConnection (acute angle)";
						}
					}
					else if( dDistMax < dDistCorner ){
						if( bm.vecX().dotProduct(ptMax - ptMin) > 0 ){
							//Obtuse angled corner
							sScriptName = "VKP-CornerConnection (obtuse angle)";
						}
						else{
							//Acute angled corner
							sScriptName = "VKP-CornerConnection (acute angle)";
						}
					}
					else{
						//T-Connection
						sScriptName = "VKP-T-Connection";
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
