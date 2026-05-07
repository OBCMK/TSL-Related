#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
15.04.2010  -  version 1.0

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl adds a metalpart at a stud-bottomplate connection
/// </summary>

/// <insert>
/// Select an element and a stud
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.00" date="15.04.2010"></version>

/// <history>
/// AS - 1.00 - 15.04.2010 	- Pilot version
/// </history>

double dEps = Unit(0.01, "mm");

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	
	Element el = getElement(T("|Select an element|"));
	Beam bm = getBeam(T("|Select a stud|"));
	
	// beam must be vertical
	if( abs(abs(bm.vecX().dotProduct(el.vecY()) - 1)) > dEps ){
		// beam is not vertical
		reportWarning(TN("|Selected beam is not a vertical beam|"));
		eraseInstance();
		return;
	}
	
	// find T-Connection
	Beam arBm[] = el.beam();
	Beam arBmIntersect[] = Beam().filterBeamsHalfLineIntersectSort(arBm, bm.ptCen(), -el.vecY());
	Beam arBmT[] = bm.filterBeamsTConnection(arBmIntersect, U(10), true);
	if( arBmT.length() == 0 ){
		reportWarning(TN("|No valid T-Connection found!|"));
		eraseInstance();
		return;
	}
	Beam bmT = arBmT[0];
	_Element.append(el);
	_Beam.append(bm);
	_Beam.append(bmT);
	
	return;
}

// check selected elements and beams
if( _Element.length() == 0 || _Beam.length() < 2 ){
	eraseInstance();
	return;
}

Display dpMp(-1);
dpMp.addHideDirection(_ZW);

Display dpTop(-1);
dpTop.addViewDirection(_ZW);

// selected element
Element el = _Element[0];

Point3d ptMp = _Pt0 + _Y0 * _Y0.dotProduct(_Pt1 - _Pt0);
ptMp.vis(1);

double dWMp = U(50);
double dHMp = U(5);
double dLPlate1 = U(50);
double dLPlate2 = U(115);
Body bdPlate1(ptMp, _Y0, _Z0, _X0, dWMp, dLPlate1, dHMp, 1, 0, -1);
bdPlate1.vis(3);
PLine plPlate2(_Y0);
plPlate2.addVertex(ptMp - _Z0 * .5 * dWMp);
plPlate2.addVertex(ptMp + _Z0 * .5 * dWMp);
plPlate2.addVertex(ptMp + _Z0 * .5 * dWMp - _X0 * dHMp);
plPlate2.addVertex(ptMp - _X0 * dLPlate2);
plPlate2.addVertex(ptMp - _Z0 * .5 * dWMp - _X0 * dHMp);
plPlate2.close();
Body bdPlate2(plPlate2, _Y0 * dHMp);
bdPlate2.vis(2);

Body bdMp = bdPlate1;
bdMp.addPart(bdPlate2);

dpMp.draw(bdMp);

double dR = .5 * dWMp;
PLine plMpTop(_X0);
plMpTop.createCircle(ptMp + _Y0 * dR, -_X0, dR);
dpTop.draw(plMpTop);

PLine plMpTriangle(_X0);
plMpTriangle.addVertex(ptMp);
plMpTriangle.addVertex(ptMp + _Y0 * dR * (1 + cos(60)) + _Z0 * dR * sin(120));
plMpTriangle.addVertex(ptMp + _Y0 * dR * (1 + cos(60)) - _Z0 * dR * sin(120));
plMpTriangle.close();
PlaneProfile ppMpTop(CoordSys(ptMp, _Y0, _Z0, _X0));
ppMpTop.joinRing(plMpTriangle, _kAdd);
dpTop.draw(ppMpTop, _kDrawFilled);


#End
#BeginThumbnail

#End
