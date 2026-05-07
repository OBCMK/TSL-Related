#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
11.02.2008  -  version 0.2



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 0
#MinorVersion 2
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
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
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 24.01.2008
* version 0.1: Pilot version
* date: 11.02.2008
* version 0.2: Erase function is implemented in Master (shape)
*
*/

if( _Map.length() == 0 )return;

if( _Map.hasPoint3d("PtOrigin") ){
	_Pt0 = _Map.getPoint3d("PtOrigin");
}

if( _Map.hasEntity("TslShape") ){
	_Entity.append(_Map.getEntity("TslShape"));
}

if( _Entity.length() == 0 ){
	reportWarning("\nLink to shape tsl is not valid!");
	eraseInstance();
	return;
}	

Entity ent = _Entity[0];
TslInst tslShape = (TslInst)ent;

if( tslShape.bIsValid() ){
	Map mapShape = tslShape.map();
	Map mapBeams;
	if( mapShape.hasMap("Beam[]") ){
		mapBeams = mapShape.getMap("Beam[]");
		for( int i=0;i<mapBeams.length();i++ ){
			if( !mapBeams.hasMap(i) )continue;
			Map mapBeam = mapBeams.getMap(i);
			if( mapBeam.hasEntity("TslBeam") ){
				Entity ent = mapBeam.getEntity("TslBeam");
				if( ent.handle() == _ThisInst.handle() ){
					mapBeam.setPLine("PLine", _Map.getPLine("PLine"));
					mapBeams.removeAt(i, FALSE);
					mapBeams.appendMap("Beam", mapBeam);
					mapBeams.swapLastWith(i);
					mapShape.setMap("Beam[]", mapBeams);
					tslShape.setMap(mapShape);
					break;
				}
			}
		}
	}
}

//Draw frame
Display dpBeam(4);
if( _Map.hasPLine("PLine") ){
	PLine plBeam = _Map.getPLine("PLine");
	dpBeam.draw(plBeam);
}


#End
#BeginThumbnail



#End
