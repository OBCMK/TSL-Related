#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
24.11.2009  -  version 1.0




#End
#Type S
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 0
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

/// <version  value="1.00" date="24.11.2009"></version>

/// <history>
/// 1.00 - 24.11.2009 - 	Pilot version
/// </hsitory>

//Script uses mm
double dEps = U(.1,"mm");

//Symbol size
double dSymbolSize = U(50);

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
for( int i=0;i<arETool.length();i++ ){
	Entity ent = arETool[i];
	TslInst tsl = (TslInst)ent;
	if( !tsl.bIsValid()) continue;
	Map mapBm = tsl.map();
	PLine pl = mapBm.getPLine("Nailplate");
	Display dpPL(1);
	dpPL.draw(pl);
}

GenBeam arGBm[0];
for( int i=0;i<_Map.length();i++ ){
	if( _Map.hasEntity(i) ){
		Entity ent = _Map.getEntity(i);
		GenBeam gBm = (GenBeam)ent;
		
		if( !gBm.bIsValid() )
			continue;
			
		arGBm.append(gBm);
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

String sSubAssemblyName;
for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	String sPosNum = gBm.posnum();
	String sDistance;
	sDistance.formatUnit(gBmMain.vecX().dotProduct(gBm.ptCen() - gBmMain.ptCen()), 2, 0);
	String sSubString = sPosNum + sDistance;
	sSubAssemblyName += sSubString;
	if( i != (arGBm.length() - 1) ){
		sSubAssemblyName += "-";
	}
}

setCompareKey(sSubAssemblyName);
setSubAssemblyName(sSubAssemblyName);

_Map.setString("SubAssemblyName", sSubAssemblyName);

Display dp(1);
dp.textHeight(dSymbolSize);
dp.draw("SA", _Pt0, _XW, _YW, 1, 1, _kDeviceX);
dp.textHeight(.5*dSymbolSize);
dp.draw("truss", _Pt0, _XW, _YW, 1, -2, _kDeviceX);





#End
#BeginThumbnail





#End
