#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
27.04.2010  -  version 1.06
#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This maintains the integrate tool for a T-Connection
/// </summary>

/// <insert>
/// Select an element and a point
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.06" date="27.04.2010"></version>

/// <history>
/// 1.00 - 20.07.2005 - 	Pilot version
/// 1.01 - 17.10.2005 - 	Check direction of vectors and act accordingly
/// 1.02 - 28.10.2005 - 	Width of mill is 39mm
/// 1.03 - 29.09.2006 - 	Solve tollerance issue
/// 1.04 - 19.10.2007 - 	Change default value to 8mm
/// 1.05 - 15.05.2009 - 	Always mill the full beam width
/// 1.06 - 27.04.2010 - 	Remove fixed 39 mm, add gap as property
/// </hsitory>

Unit (1,"mm");

setMarbleDiameter(U(1));

PropDouble dDepth(0,U(8),T("Depth"));
dDepth.setFormat(_kLength);

PropDouble dGap(1, U(1), T("|Gap|"));
dGap.setFormat(_kLength);

Cut cut(_Pt0 + _X0 * dDepth, _Z1);
_Beam0.addTool(cut, 1);

_X0.vis(_Pt0,1);

double dH0 = _H0;
double dW0 = _W0;
Vector3d vZ0 = _Z0;
Vector3d vY0 = _Y0;
Vector3d vy = vZ0.crossProduct(_Z1);
vy.vis(_Pt0,2);
if( vy.length() < .9999 ){
	dH0 = _W0;
	dW0 = _H0;
	vZ0 = _Y0;
	vY0 = _Z0;
	vy = vZ0.crossProduct(_Z1);
}

dH0 += dGap;
dW0 += dGap;

if( _X0.dotProduct(vy) < 0 ) vy = -vy;
vy.vis(_Pt0,3);

double dAngle = _X0.angleTo(_Z1,vZ0);

Point3d ptBmCut = _Pt0 + vy * 0.5 * dW0/cos(dAngle) + _X0 * dDepth;// / cos(dAngle);
ptBmCut.vis();

BeamCut bmCut(ptBmCut, vZ0, vy, _Z1, 2*dH0, (dW0/cos(dAngle) + dDepth * abs(sin(dAngle))), 1.001*dDepth * cos(dAngle), 0, -1, -1);
_Beam1.addTool(bmCut);








#End
#BeginThumbnail









#End
