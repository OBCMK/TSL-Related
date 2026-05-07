#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
if (_bOnInsert) {
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	PrEntity ssE(T("select the MEP objects of type conduit"), Entity());
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();
		for( int e=0;e<arEnt.length();e++ ){
			Entity ent = arEnt[e];
			
			String arSValidObjectTypes[] = {
				"AecbDbConduit"//,
//				"AecbDbConduitFitting"
			};
			String sObjectType = ent.typeName();

			if( arSValidObjectTypes.find(sObjectType) != -1 ) {
	                  _Entity.append(ent);
			}
		}
	}
	
	PrEntity ssBeams(T("Select a set of beams"), Beam());
	if( ssBeams.go() ){
		_Beam.append(ssBeams.beamSet());
	}
	
	return;
}

if( _Entity.length() == 0 ){eraseInstance(); return;}
Display dp(-1);

Body bdAllEnt;
String arSKeys[] = {"Size", "Length"};
for( int e=0;e<_Entity.length();e++ ){
	Entity ent = _Entity[e];
	
	Map mapEnt = ent.getAutoPropertyMap(arSKeys);
	double dSize = mapEnt.getDouble("Size");
	double dLength = mapEnt.getDouble("Length");
	if( (dSize * dLength) <= 0 ){
		continue;
	}
	
	Body bdEnt = ent.realBody();
	
	CoordSys csEnt = ent.coordSys();
	Vector3d vxEnt = csEnt.vecX();
	Vector3d vyEnt = csEnt.vecY();
	Vector3d vzEnt = csEnt.vecZ();
	csEnt.vis();
	
	double dEntLength = bdEnt.lengthInDirection(vxEnt);
	Drill drill(csEnt.ptOrg(), vxEnt, dEntLength, .5 * dSize);
	drill.addMeToGenBeamsIntersect(_Beam);
	
	bdAllEnt.addPart(bdEnt);
}




#End
#BeginThumbnail

#End
