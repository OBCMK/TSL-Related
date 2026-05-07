#Version 8
#BeginDescription
This tool allows to add a Slot operation on the head of a beam. The slot is located at the center plane of the beam, or alternatively offset from that plane. It is also possible to rotate that plane. The point selected determines the depth of the slot.

#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tool allows to add a Slot operation on the head of a beam. 
/// The slot is located at the center plane of the beam, or alternatively offset from that plane. 
/// It is also possible to rotate that plane. The point selected determines the depth of the slot.
/// </summary>

/// <insert Lang=en>
/// This tsl can be appended to a beam. One beam and one point needs to be selected. The point determines 
/// the head side of the beam on which the slot is added.
/// </insert>

/// <property name="|Slot rotation angle|">
/// This angle allows to rotate the plane of the slot. Since the entry point is always located at the head of the beam,
/// this angle cannot be 90 degrees. The angle value must be between
/// </ property >

/// <version  value="1.0" date="22feb10" author="KR"></version>

Unit(1,"mm");

PropDouble pOffset(0,0,T("|Offset from beam center|"));
PropDouble pThickness(1,U(6),T("|Slot blade thickness|"));
PropDouble pRotationAngle(2,0,T("|Slot rotation angle|"));
pRotationAngle.setFormat(_kAngle);

double dRotate = pRotationAngle;
if (pRotationAngle<-89 || pRotationAngle>89) {
	pRotationAngle.setDescription(T("|The rotation angle must be between -89 and 89 degrees.|"));
	dRotate = 0;
}


// some defines
Beam bm = _Beam0;
Vector3d vecXBm = _X0;
Vector3d vecYBm = _Y0;
Vector3d vecZBm = _Z0;
double dZ = _H0;
double dW =  _W0;
Point3d ptCen = bm.ptCen();
double dLen = _LMax0-_LMin0;

// define tool

Vector3d vecTool = -vecXBm;
Vector3d vecSide = vecZBm;
vecSide.vis(_Pt0,1);

vecTool = vecTool.rotateBy(dRotate, vecSide);
Vector3d vecThickness= vecTool.crossProduct(vecSide);
vecThickness.normalize();

vecThickness.vis(_Pt0,1);
vecTool.vis(_Pt0,1);


Point3d ptHead = ptCen + 0.5*dLen*vecXBm;
ptHead.vis(1);

Point3d ptInsert = _Pt0;
ptInsert += pOffset*vecYBm;

double dDepthHead = _X0.dotProduct(ptHead-ptInsert);
double dDepth = dDepthHead/cos(dRotate);

Slot slt(ptInsert , vecSide, vecThickness, vecTool, dZ, pThickness, dDepth,0,0,-1);
bm.addTool(slt);

Display dp(-1);
dp.draw(PLine(ptInsert, ptInsert - dDepth*vecTool));
Vector3d vecArrowH1 = vecTool.rotateBy(45,vecSide);
dp.draw(PLine(ptInsert, ptInsert - 0.707*pThickness*vecArrowH1));
Vector3d vecArrowH2 = vecTool.rotateBy(-45,vecSide);
dp.draw(PLine(ptInsert, ptInsert - 0.707*pThickness*vecArrowH2));


#End
#BeginThumbnail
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
M.;;1K<A;N_B`XX!\J'L7(QST0')Y(!]'+XPIIXBILMO46'I.6P[PCX1OO'&J
M/;V[O;:5;OMOK]1R#U\J+/!D(ZGH@.3R0#]#:-H>E^'M/2PTBP@L[9<'9"F-
MQ``W,>K-@#+')..34FE:58Z)I=OINFVR6UG;ILBB3HH_F23DDGDDDGDU<K'$
M8B=>7-(]>G35-604445@:!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`5Y7\3/`^H2:F/&7AN!9]1A@\J]L`@!NX@<[E(&3(!@=R0J@=-K>J44$RB
MI*S/GKP9X0N/B7JIUF_CGM?#$6(XU8[)+S'WD7!^5=V0[@\A54<ABOT#!!#:
MV\5O;Q)#!$@2..-0JHH&``!P`!QBI**;DVDNPH0C!<L0HHHI%A1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
G%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`?__9
`

#End
