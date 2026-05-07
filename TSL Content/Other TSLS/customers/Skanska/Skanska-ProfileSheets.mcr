#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
02.06.2010  -  version 1.03



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl applies a profile to sheeting in a specified zone
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.03" date="02.06.2010"></version>

/// <history>
/// 1.00 - 02.06.2010 - 	Pilot version
/// 1.01 - 02.06.2010 - 	Mirror the profile
/// 1.02 - 02.06.2010 - 	10x6 milling at the inside
/// 1.03 - 02.06.2010 - 	12 and 15 side switched
/// </history>

// properties
int arNZone[] = {1,2,3,4,5,6,7,8,9,10};
PropInt nZone(0, arNZone, T("|Zone|"));

double arDElX[0];			double arDElZ[0];			double arDBmCutElX[0];			double arDBmCutElZ[0];
arDElX.append(U(12));		arDElZ.append(U(11));		arDBmCutElX.append(U(-24));		arDBmCutElZ.append(U(-22));
arDElX.append(U(32));		arDElZ.append(U(6));		arDBmCutElX.append(U(10));		arDBmCutElZ.append(U(-12));
arDElX.append(U(69));		arDElZ.append(U(6));		arDBmCutElX.append(U(10));		arDBmCutElZ.append(U(-12));
arDElX.append(U(106));	arDElZ.append(U(6));		arDBmCutElX.append(U(10));		arDBmCutElZ.append(U(-12));
arDElX.append(U(125));	arDElZ.append(U(11));		arDBmCutElX.append(U(30));		arDBmCutElZ.append(U(22));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance(); return;}
	
	if( _kExecuteKey == "" )
		showDialog();
	
	PrEntity ssE(T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();

		String strScriptName = "Skanska-ProfileSheets"; // name of the script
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
	
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

int nShZone = nZone;
if( nShZone > 5 )
	nShZone = 5 - nShZone;

Element el = _Element[0];
//Coordinate system
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = csEl.ptOrg();

Sheet arSh[] = el.sheet(nShZone);

for( int i=0;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	PlaneProfile ppSh = sh.profShape();
	LineSeg lnSegMinMax = ppSh.extentInDir(vxEl);
	Point3d ptShStart = lnSegMinMax.ptStart();
	ptShStart += vyEl * vyEl.dotProduct(sh.ptCen() - ptShStart);
	ptShStart.vis(1);
		
	for( int j=0;j<arDElX.length();j++ ){
		double dElX = arDElX[j];
		double dElZ = arDElZ[j];
		double dBmCutElX = arDBmCutElX[j];
		double dBmCutElZ = arDBmCutElZ[j];
		
		BeamCut bc	(	ptShStart + vxEl * dElX + vzEl * dElZ,
							-vyEl,		vxEl,								vzEl,
							U(5000),	abs(dBmCutElX),					abs(dBmCutElZ), 
							0,			abs(dBmCutElX)/dBmCutElX,		abs(dBmCutElZ)/dBmCutElZ
						);
		sh.addToolStatic(bc);
	}
}

eraseInstance();

#End
#BeginThumbnail



#End
