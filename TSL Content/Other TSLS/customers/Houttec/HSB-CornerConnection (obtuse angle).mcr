#Version 7
#BeginDescription




#End
#Type G
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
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
* Revised: Alberto Jena 060109 (v1.01)
* Change: First revision
*
*/

//set marblediamter
setMarbleDiameter(U(4,"mm"));

_X0.vis(_Pt0,1);
_Y0.vis(_Pt0,2);
_Z0.vis(_Pt0,3);
_X1.vis(_Pt0,4);
_Y1.vis(_Pt0,5);
_Z1.vis(_Pt0,6);


// calc the cuts

Cut ct0(_Pt0T, _X0);
Cut ct1(_Pt0T, -_X0);
_Beam0.addTool(ct0,TRUE);
_Beam1.addTool(ct1,TRUE);





#End
#BeginThumbnail




#End
