#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
26.05.2010  -  version 1.8

































#End
#Type S
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// 
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.08" date="26.05.2010"></version>

/// <history>
/// 1.00 - 18.11.2009 - 	Pilot version
/// 1.01 - 20.11.2009 -  Create another visual representation
/// 1.02 - 20.11.2009 -  Remove existing subAssembly during insert
/// 1.03 - 11.12.2009 -  Reset map in insert fro every main beam
/// 1.04 - 02.02.2010 -  Include hsbId's as valid main beams
/// 1.05 - 17.03.2010 -  Set compare key to subLabel2 of the main beam, this can be used to separte the different subAssmebly beams while assigning posnums
/// 1.06 - 24.03.2010 -  Undo the changes of version 1.05
/// 1.07 - 06.04.2010 -  Set dependency on genBeams
/// 1.08 - 26.05.2010 -	Also take the y-position into account while creating the compare-key
/// </hsitory>

//Script uses mm
double dEps = U(.1,"mm");

//Symbol size
double dSymbolSize = U(50);

int arNValidBeamTypes[] = {
	_kDakCenterJoist,
	_kDakLeftEdge,
	_kDakRightEdge
};

String arSValidHsbIDs[] = {
	"41*"
};

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	PrEntity ssE(T("|Select beams & sheets|"), GenBeam());
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();
		
		Beam arBmMain[0];
		Beam arBmSub[0];
		Sheet arShSub[0];
		for( int i=0;i<arEnt.length();i++ ){
			Beam bm = (Beam)arEnt[i];
			int bIsBeam = bm.bIsValid();
			Sheet sh = (Sheet)arEnt[i];
			int bIsSheet = sh.bIsValid();
			
			int bIsMainBeam = FALSE;
			if( arNValidBeamTypes.find(bm.type()) != -1 ){
				bIsMainBeam = TRUE;
			}
			for( int j=0;j<arSValidHsbIDs.length();j++ ){
				String sValidHsbID = arSValidHsbIDs[j];
				String sHsbID = bm.hsbId();
				
				if( sHsbID == sValidHsbID ){
					 bIsMainBeam = TRUE;
					break;
				}
				else if( sValidHsbID.right(1) == "*" ){
					String sStart = sValidHsbID.left(sValidHsbID.length() - 1);
					if( sHsbID.left(sStart.length()) == sStart ){
						bIsMainBeam = TRUE;
						break;
					}
				}
			}
			
			if( bIsBeam && bIsMainBeam ){
				arBmMain.append(bm);
			}
			else if( bIsBeam) {
				arBmSub.append(bm);
			}
			else if( bIsSheet ){
				arShSub.append(sh);
			}
		}
		
		// insert this tsll for each main beam
		String strScriptName = "Byggma-SA_SingleBeam"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[1];
		Element lstElements[0];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		
		
		for( int i=0;i<arBmMain.length();i++ ){
			Beam bm = arBmMain[i];
			
			// map be reinstantiated every new beam
			Map mapTsl;
			mapTsl.setInt("MasterToSatellite", TRUE);
			setCatalogFromPropValues("MasterToSatellite");
			
			
			//remove allready existing subAssembly tsls
			TslInst tslSA = bm.subAssembly();
			if( tslSA.bIsValid() && tslSA.scriptName() == strScriptName )
				tslSA.dbErase();			
			
			// get the envelope body, without the extrusion profile but with the cuts applied.
			Body bdBm = bm.envelopeBody(FALSE, TRUE);
			Beam arBmNotThis[] = bm.filterGenBeamsNotThis(arBmSub);
			
//			Beam arBmSubParallel[] = bm.filterBeamsParallel(arBmSub);
//			Beam arBmIntersect[] = bm.filterBeamsCapsuleIntersect(arBmNotThis);
//			reportMessage("\n"+ arBmIntersect.length());
			
			// add intersecting beams
			for( int j=0;j<arBmNotThis.length();j++ ){
				Beam bmOther = arBmNotThis[j];
				// check orientation
				if( abs(bm.vecX().dotProduct(bmOther.vecX())) < 0.9 )
					continue;
				double d=abs(bm.vecX().dotProduct(bmOther.vecX()));
//				reportNotice(TN("d\t")+d);
				Body bdBmOther = bmOther.realBody();
				if( bdBmOther.hasIntersection(bdBm) ){
					int bIntersection = bdBmOther.intersectWith(bdBm);
					reportNotice("\nVolume: \t"+bdBmOther.volume());
					if( bdBmOther.volume() > U(1000) )
						mapTsl.appendEntity("SubEntity", bmOther);
				}
			}
			
			// add intersection sheets
			for( int j=0;j<arShSub.length();j++ ){
				Sheet sh = arShSub[j];
				Body bdSh = sh.envelopeBody();
				if( bdBm.hasIntersection(bdSh) )
					mapTsl.appendEntity("SubEntity", sh);
			}
			
			vecUcsX = bm.vecX();
			vecUcsY = bm.vecZ();
			lstBeams[0] = bm;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mapTsl);
		}		
	}
	
	eraseInstance();
	return;
}

// set props, only done straight after insert
if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

//Check if there is a valid beam present
if( _Beam.length() != 1 ){
	eraseInstance();
	return;
}


if( _GenBeam.length() == 0 ){
	_GenBeam.append(_Beam0);
}
GenBeam gBmMain = _GenBeam[0];

Element el = gBmMain.element();
exportWithElementDxa(el);
assignToElementGroup(el);

_XE = -_XU;
_YE = _YU;
_ZE = _XE.crossProduct(_YE);
CoordSys csThisInst = _ThisInst.coordSys();
csThisInst.vis();

Entity arETool[] = _Beam0.eToolsConnected();
int nNrOfNailPlates = 0;
for( int i=0;i<arETool.length();i++ ){
	Entity ent = arETool[i];
	TslInst tsl = (TslInst)ent;
	if( !tsl.bIsValid()) continue;
	Map mapBm = tsl.map();
	PLine pl = mapBm.getPLine("Nailplate");
	Display dpPL(1);
	dpPL.draw(pl);
	nNrOfNailPlates++;
}

GenBeam arGBm[0];
int nNrOfBeams = 0;
int nNrOfSheets = 0;
for( int i=0;i<_Map.length();i++ ){
	if( _Map.hasEntity(i) ){
		Entity ent = _Map.getEntity(i);
		GenBeam gBm = (GenBeam)ent;
		gBm.realBody().vis();		
		if( !gBm.bIsValid() )
			continue;
		
		arGBm.append(gBm);
		
		if( ((Beam)gBm).bIsValid() )
			nNrOfBeams++;
		else if( ((Sheet)gBm).bIsValid() )
			nNrOfSheets++;
	}
}

//order entities
GenBeam gBmSort;
for(int s1=1;s1<arGBm.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( arGBm[s11].posnum() < arGBm[s2].posnum() ){
			arGBm.swap(s2, s11);
			s11=s2;
		}
	}
}

// create subassembly name
_Entity.append(gBmMain);
setDependencyOnEntity(gBmMain);

String sSubAssemblyName = gBmMain.posnum();
for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	_Entity.append(gBm);
	setDependencyOnEntity(gBm);

	String sPosNum = gBm.posnum();
	String sDistance;
	sDistance.formatUnit( (gBmMain.vecX().dotProduct(gBm.ptCen() - gBmMain.ptCen()) - gBmMain.vecY().dotProduct(gBm.ptCen() - gBmMain.ptCen())), 2, 0 );
	String sSubString = sPosNum + sDistance;
	sSubAssemblyName += sSubString;
	if( i != (arGBm.length() - 1) ){
		sSubAssemblyName += "-";
	}
}

setCompareKey(sSubAssemblyName);
setSubAssemblyName(sSubAssemblyName);

_Map.setString("SubAssemblyName", sSubAssemblyName);

Display dp(-1);
dp.textHeight(dSymbolSize);
dp.draw("SA", _Pt0, _XW, _YW, 1, 1, _kDeviceX);
dp.textHeight(.2*dSymbolSize);
dp.draw("single beam", _Pt0, _XW, _YW, 1, -2, _kDeviceX);


_Map.setString("BeamNumber", gBmMain.posnum());
_Map.setInt("Sheets", nNrOfSheets);
_Map.setInt("Beams", nNrOfBeams);
_Map.setInt("NailPlates", nNrOfNailPlates);







#End
#BeginThumbnail







#End
