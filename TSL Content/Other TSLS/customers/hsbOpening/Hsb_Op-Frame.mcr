#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
11.02.2008  -  version 0.5



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 0
#MinorVersion 5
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
* date: 23.01.2008
* version 0.1: Pilot version
* version 0.2: Create link between Shape and Frame
* date: 24.01.2008
* version 0.3: Try to figure out how the link between the shape and the frame should work
* version 0.4: Figured out how the link between the shape and the frame works -> Solved
* date: 11.02.2008
* version 0.5: Delete implemented in master (shape)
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
	Map mapFrames;
	if( mapShape.hasMap("Frame[]") ){
		mapFrames = mapShape.getMap("Frame[]");
		for( int i=0;i<mapFrames.length();i++ ){
			if( !mapFrames.hasMap(i) )continue;
			Map mapFrame = mapFrames.getMap(i);
			if( mapFrame.hasEntity("TslFrame") ){
				Entity ent = mapFrame.getEntity("TslFrame");
				if( ent.handle() == _ThisInst.handle() ){
					mapFrame.setPLine("PLine", _Map.getPLine("PLine"));
					mapFrames.removeAt(i, FALSE);
					mapFrames.appendMap("Frame", mapFrame);
					mapFrames.swapLastWith(i);
					mapShape.setMap("Frame[]", mapFrames);
					tslShape.setMap(mapShape);
					break;
				}
			}
		}
	}
}

//Draw frame
Display dpFrame(2);
if( _Map.hasPLine("PLine") ){
	PLine plFrame = _Map.getPLine("PLine");
	dpFrame.draw(plFrame);
}


#End
#BeginThumbnail



#End
