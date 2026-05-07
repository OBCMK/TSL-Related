#Version 7
#BeginDescription


#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
//The default insert of a t-connection forces the user to:
//1.  Select two beams.
//2.  Select the female beam
//3.  Select an insertion point 

//This script uses mm.
Unit(1,"mm");

//Allow user define Thickness of the support plate.
PropDouble plateTh(2,U(1.5),"Thickness Of Support Plate");

//Define variable names for the sizes of the different JHA connections
double dSize = U(60);
double dThickness = U(5);
double plateWt = U(60);


//	Cut the male beam at the contact surface of both beams, stretch if needed.
Cut ct(_Pt0,_Z1);
//	Add the cut to the beam.
_Beam0.addTool(ct,1);

_Pt0.vis(3);
//	Define vectors in male beam.
Vector3d x0 = _X0;x0.vis(_Pt0,1);
Vector3d z0 = _Z0;z0.vis(_Pt0,150);
//	Vector y is crossproduct of z and x vector,
// 	because those two are always in the same direction (see predefined variabels in the HELP).
Vector3d y0 = z0.crossProduct(x0);y0.vis(_Pt0,3);

//	Point3d pt = _Beam1.ptCen();
//	Define vectors of female beam.
Vector3d x1 = _X1;x1.vis(_Pt0,1);
Vector3d y1 = _Y1;y1.vis(_Pt0,3);
Vector3d z1 = _Z1;z1.vis(_Pt0,150);

//calculate the angle between the 2 beams.
//The angle is used to calculate the two points at the left and right side of the contact surface between the 2 beams.
double dBmAngle = abs( _W0/cos(y0.angleTo(x1)) );
//Calculate the two points at the left and right side of the contact surface between the 2 beams.
Point3d ptRBot = _Pt0 + x1*0.5*dBmAngle - z0*0.5*_H0;ptRBot.vis();
Point3d ptLBot = _Pt0 - x1*0.5*dBmAngle - z0*0.5*_H0;ptLBot.vis();
Point3d ptRTop = _Pt0 + x1*0.5*dBmAngle + z0*0.5*_H0;ptRTop.vis();
Point3d ptLTop = _Pt0 - x1*0.5*dBmAngle + z0*0.5*_H0;ptLTop.vis();

//	Define variables for the different sizes of the hanger.
//	Values to be set based on the size of the Beams.
double hHeight;
double bDepth;
double cHeight;
double hType;
double extendTop;
double extendBack;
double extendUnder;


// Set the values for the Hanger Height (hHeight), Hanger Base Depth (bDepth)
// cHeight and Hanger Type (hType), hType 1 is JHA270, hType 2 is JHA450.
if (_W0 >= 38 && _W0 < 44 && _H0 >= 125 && _H0 < 200)
	{
	hHeight = U(271);
	bDepth = U(50);
	cHeight = U(113);
	hType = 1;
	}

else if (_W0 >= 38 && _W0 < 44 && _H0 >= 200)
	{
	hHeight = U(481);
	bDepth = U(50);
	cHeight = U(191);
	hType = 2;
	}

else if (_W0 >= 44 && _W0 < 50 && _H0 >= 125 && _H0 < 200)
	{
	hHeight = U(268);
	bDepth = U(50);
	cHeight = U(110);
	hType = 1;
	}

else if (_W0 >= 44 && _W0 < 50 &&  _H0 >= 200){
	hHeight = U(478);
	bDepth = U(50);
	cHeight = U(188);
	hType = 2;
	}



else if (_W0 >= 50 && _W0 < 63 && _H0 >= 125 && _H0 < 200)
	{
	hHeight = U(265);
	bDepth = U(50);
	cHeight = U(107);
	hType = 1;
	}

else if (_W0 >= 50 && _W0 < 63 &&  _H0 >= 200){
	hHeight = U(475);
	bDepth = U(50);
	cHeight = U(185);
	hType = 2;
	}


else if (_W0 >= 63 && _W0 < 75 && _H0 >= 125 && _H0 < 200)
	{
	hHeight = U(260);
	bDepth = U(50);
	cHeight = U(102);
	hType = 1;
	}

else if (_W0 >= 63 && _W0 < 75 &&  _H0 >= 200){
	hHeight = U(469);
	bDepth = U(50);
	cHeight = U(179);
	hType = 2;
	}

else if (_W0 >= 75 && _W0 < 100 && _H0 >= 150 && _H0 < 175)
	{
	hHeight = U(279);
	bDepth = U(50);
	cHeight = U(121);
	hType = 1;
	}

else if (_W0 >= 75 && _W0 < 100 &&  _H0 >= 175){
	hHeight = U(463);
	bDepth = U(50);
	cHeight = U(173);
	hType = 2;
	}



//  If statement checks if the Height of Beam 0 is greater or equal
//  to 125mm. If it is less then skip to the end of the TSL and quit
//  with an error message that the beams are too small.
if (_H0 >= 125 && _W0 >=38)
{ 			
		//  Point ptLeftC and ptRightC are at the top of the C Height and this point is on all the hangers
		//  so the next points are created before the next if statement.
		//  Values for the extend are:
		//  extendTop if the hanger extends across the top of the beam
		//  extendBack if the hanger extends across the top of the beam and down part or all of the back
		//  extendUnder if the hanger extends across the top of the beam and down part or all of the back and under the beam.
		Point3d ptLeftC = ptLBot + cHeight*z0 + plateTh*y0;ptLeftC.vis(1);
		Point3d ptLeftC2 = ptLeftC + plateWt*y0;ptLeftC2.vis(1);
		Point3d ptRightC = ptRBot + cHeight*z0 - plateTh*y0;ptRightC.vis(1);
		Point3d ptRightC2 = ptRightC - plateWt*y0;ptRightC2.vis(1);
		extendTop = hHeight - (_W1);
		extendBack =  hHeight - (_W1 + _H1);
		extendUnder = hHeight - (_W1 + _W1 + _H1);
		
		// If statement checks if the height of Beam1 is greater than the hHeight (Hanger Height) for
		// the beam you have selected. If the hHeight is greater use the following set of lines to draw the
		//  hanger up the front of Beam1 only.
		if (_W1 > hHeight)
		{  
			Point3d ptLeftEnd = ptLeftC + (hHeight - cHeight)*z0;ptLeftEnd.vis(3);
			Point3d ptLeftEnd2 = ptLeftEnd + plateWt*y0;ptLeftEnd2.vis(3);
			Point3d ptRightEnd = ptRightC + (hHeight - cHeight)*z0;ptRightEnd.vis(3);
			Point3d ptRightEnd2 = ptRightEnd - plateWt*y0;ptRightEnd2.vis(3);
			PLine plLeftFront(ptLeftC,ptLeftEnd,ptLeftEnd2,ptLeftC2);plLeftFront.close();plLeftFront.vis(3);
			PLine plRightFront(ptRightC,ptRightEnd,ptRightEnd2,ptRightC2);plRightFront.close();plRightFront.vis(3);
			MetalPart (plLeftFront, plateTh*-x0,1);
			MetalPart (plRightFront, plateTh*-x0,1); 

		}

		else 
		{
						// If the hHeight is greater than W1 (Beam 1 Height) then the hanger goes across the top of Beam 1
						// Use the following if statement to check if the hHeight is less than or equal to the Height + Width
						// of Beam 1. If this is so, then the Hanger only goes up the front and along all or part of Beam1
						// but not down the back of Beam 1.
							Point3d ptLeftTop = ptLBot + _W1*z0 + plateTh*y0 + plateTh*z0;ptLeftTop.vis(2);
							Point3d ptLeftTop2 = ptLeftTop + plateWt*y0;ptLeftTop2.vis(2);
							Point3d ptRightTop = ptRBot + _W1*z0 - plateTh*y0 + plateTh*z0;ptRightTop.vis(2);
							Point3d ptRightTop2 = ptRightTop - plateWt*y0;ptRightTop2.vis(2);
						if (hHeight > _W1 && hHeight <= _W1 + _H1 )
						{
							Point3d ptLeftTopEnd = ptLeftTop + extendTop*x0;ptLeftTopEnd.vis(3);
							Point3d ptLeftTopEnd2 = ptLeftTopEnd + plateWt*y0;ptLeftTopEnd2.vis(3);
							Point3d ptRightTopEnd = ptRightTop + extendTop*x0;ptRightTopEnd.vis(3);
							Point3d ptRightTopEnd2 = ptRightTopEnd - plateWt*y0;ptRightTopEnd2.vis(3);
							PLine plLeftFront(ptLeftC,ptLeftTop,ptLeftTop2,ptLeftC2);plLeftFront.close();plLeftFront.vis(3);
							PLine plLeftTop(ptLeftTop,ptLeftTopEnd,ptLeftTopEnd2,ptLeftTop2);plLeftTop.close();plLeftTop.vis(3);
							PLine plRightFront(ptRightC,ptRightTop,ptRightTop2,ptRightC2);plRightFront.close();plRightFront.vis(3);
							PLine plRightTop(ptRightTop,ptRightTopEnd,ptRightTopEnd2,ptRightTop2);plRightTop.close();plRightTop.vis(3);
							MetalPart (plLeftFront, plateTh*-x0,1);
							MetalPart (plLeftTop, plateTh*-z0,1);
							MetalPart (plRightFront, plateTh*-x0,1);
							MetalPart (plRightTop, plateTh*-z0,1);
						}
						
						//  This is an if statement to check if the hHeight is greater than the Height + Width of Beam1 and
						//  less than the Width + Height + Height of Beam1.	If the statement is true then draw the hanger
						//  up the Front along the Top and Down the Back of the Beam but not underneath the Beam.
						else 
						{
									Point3d ptLeftBack = ptLeftTop + _H1*x0;ptLeftBack.vis(3);
									Point3d ptLeftBack2 = ptLeftBack + plateWt*y0;ptLeftBack2.vis(3);
									Point3d ptRightBack = ptRightTop + _H1*x0;ptRightBack.vis(3);
									Point3d ptRightBack2 = ptRightBack - plateWt*y0;ptRightBack2.vis(3);
									PLine plLeftFront(ptLeftC,ptLeftTop,ptLeftTop2,ptLeftC2);plLeftFront.close();plLeftFront.vis(4);
									PLine plLeftTop(ptLeftTop,ptLeftBack,ptLeftBack2,ptLeftTop2);plLeftTop.close();plLeftTop.vis(4);
									PLine plRightFront(ptRightC,ptRightTop,ptRightTop2,ptRightC2);plRightFront.close();plRightFront.vis(4);
									PLine plRightTop(ptRightTop,ptRightBack,ptRightBack2,ptRightTop2);plRightTop.close();plRightTop.vis(4);
									if (hHeight > _W1 + _H1 && hHeight <= _W1 + _W1 + _H1)
									{
 									Point3d ptBackEnd = ptLeftBack - extendBack*z0;ptBackEnd.vis(3);
									Point3d ptBackEnd2 = ptBackEnd + plateWt*y0;ptBackEnd2.vis(3);
 									Point3d ptBackEndRight = ptRightBack - extendBack*z0;ptBackEndRight.vis(3);
									Point3d ptBackEndRight2 = ptBackEndRight - plateWt*y0;ptBackEndRight2.vis(3);
									PLine plLeftBack(ptLeftBack,ptBackEnd,ptBackEnd2,ptLeftBack2);plLeftBack.close();plLeftBack.vis(5);
									PLine plRightBack(ptRightBack,ptBackEndRight,ptBackEndRight2,ptRightBack2);plRightBack.close();plRightBack.vis(5);
									MetalPart (plLeftFront, plateTh*-x0,1);
									MetalPart (plLeftTop, plateTh*-z0,1);
									MetalPart (plLeftBack, plateTh*x0,1);
									MetalPart (plRightFront, plateTh*-x0,1);
									MetalPart (plRightTop, plateTh*-z0,1);
									MetalPart (plRightBack, plateTh*x0,1);
									}
									
									// This else statement will apply if the hHeight is greater than the Width + Height + Height of Beam1
									//  and will draw the hanger up the front, along the top, down the back and underneath Beam1
									else
									{
									Point3d ptBackUnder = ptLeftBack - _W1*z0 - plateTh*z0;ptBackUnder.vis(3);
									Point3d ptBackUnder2 = ptBackUnder + plateWt*y0;ptBackUnder2.vis(3);
									Point3d ptBackUnderRight = ptRightBack - _W1*z0 - plateTh*z0;ptBackUnderRight.vis(3);
									Point3d ptBackUnderRight2 = ptBackUnderRight - plateWt*y0;ptBackUnderRight2.vis(3);
									Point3d ptBackEnd = ptBackUnder - extendUnder*x0;ptBackEnd.vis(4);
									Point3d ptBackEnd2 = ptBackEnd + plateWt*y0;ptBackEnd2.vis(4);
									Point3d ptBackEndRight = ptBackUnderRight - extendUnder*x0;ptBackEndRight.vis(4);
									Point3d ptBackEndRight2 = ptBackEndRight - plateWt*y0;ptBackEndRight2.vis(4);
									PLine plLeftBack(ptLeftBack,ptBackUnder,ptBackUnder2,ptLeftBack2);plLeftBack.close();plLeftBack.vis(5);
									PLine plLeftBottom(ptBackUnder,ptBackUnder2,ptBackEnd2,ptBackEnd);plLeftBottom.close();plLeftBottom.vis(6);
									PLine plRightBack(ptRightBack,ptBackUnderRight,ptBackUnderRight2,ptRightBack2);plRightBack.close();plRightBack.vis(5);
									PLine plRightBottom(ptBackUnderRight,ptBackUnderRight2,ptBackEndRight2,ptBackEndRight);plRightBottom.close();plRightBottom.vis(6);
									MetalPart (plLeftFront, plateTh*-x0,1);
									MetalPart (plLeftTop, plateTh*-z0,1);
									MetalPart (plLeftBack, plateTh*x0,1);
									MetalPart (plLeftBottom, plateTh*z0,1);
									MetalPart (plRightFront, plateTh*-x0,1);
									MetalPart (plRightTop, plateTh*-z0,1);
									MetalPart (plRightBack, plateTh*x0,1);
									MetalPart (plRightBottom, plateTh*z0,1);
									}
					 	 }


		}
		//	Once the top of the left face has been created, we can now define the points for creating the bottom part of the
		//    left face (these are the points below point C). There are two types of hanger hType 1 and hType 2, they are used 
		//    based on the height of Beam 0.
		//    hType 1 is for the JHA 270 type    hType 2 is for the JHA 450 type
		if (hType == 1)
		{
		// Create the Base for the metal part on the left face of Beam1
		Point3d ptLeftBase1 = ptLBot + U(15)*z0 + plateTh*y0;ptLeftBase1.vis(1);
		Point3d ptLeftBase2 = ptLeftBase1 - U(35)*x1 + U(35)*y1;ptLeftBase2.vis(1);
		Point3d ptLeftBase3 = ptLeftBase2 + U(10)*y1;ptLeftBase3.vis(1);
		Point3d ptLeftBase4 = ptLeftBase3 + U(5)*x1 + U(5)*y1;ptLeftBase4.vis(1);
		Point3d ptLeftBase5 = ptLeftC2  + U(30)*x1 - U(30)*y1;ptLeftBase5.vis(1);
		//  Draw the Base polyline from the points just created.
		PLine plLeftBase();
		plLeftBase.addVertex(ptLeftBase1);
		plLeftBase.addVertex(ptLeftBase2);
		plLeftBase.addVertex(ptLeftBase3);
		plLeftBase.addVertex(ptLeftBase4);
		plLeftBase.addVertex(ptLeftBase5);
		plLeftBase.addVertex(ptLeftC2);
		plLeftBase.addVertex(ptLeftC);plLeftBase.close();plLeftBase.vis(1);
		// Create the metal part on the left face
		MetalPart (plLeftBase, plateTh*-x0,1);

		// Create the Base for the metal part on the Right face of Beam1
		Point3d ptRightBase1 = ptRBot + U(15)*z0 - plateTh*y0;ptRightBase1.vis(1);
		Point3d ptRightBase2 = ptRightBase1 + U(35)*x1 + U(35)*y1;ptRightBase2.vis(1);
		Point3d ptRightBase3 = ptRightBase2 + U(10)*y1;ptRightBase3.vis(1);
		Point3d ptRightBase4 = ptRightBase3 - U(5)*x1 + U(5)*y1;ptRightBase4.vis(1);
		Point3d ptRightBase5 = ptRightC2  - U(30)*x1 - U(30)*y1;ptRightBase5.vis(1);
		//  Draw the Base polyline from the points just created.
		PLine plRightBase();
		plRightBase.addVertex(ptRightBase1);
		plRightBase.addVertex(ptRightBase2);
		plRightBase.addVertex(ptRightBase3);
		plRightBase.addVertex(ptRightBase4);
		plRightBase.addVertex(ptRightBase5);
		plRightBase.addVertex(ptRightC2);
		plRightBase.addVertex(ptRightC);plRightBase.close();plRightBase.vis(1);
		// Create the metal part on the left face
		MetalPart (plRightBase, plateTh*-x0,1);

		// Create the points for the face on the left side of Beam 0
		Point3d ptLeftFace1 = ptLBot - U(10)*x0;ptLeftFace1.vis(4);
		Point3d ptLeftFace2 = ptLeftFace1 + U(5)*z0;ptLeftFace2.vis(4);
		Point3d ptLeftFace3 = ptLeftFace2 + U(10)*x0 + U(10)*z0;ptLeftFace3.vis(4);
		Point3d ptLeftFace4 = ptLBot + cHeight*z0;ptLeftFace4.vis(4);
		Point3d ptLeftFace5 = ptLeftFace4 - U(40)*x0 - U(40)*z0;ptLeftFace5.vis(4);
		Point3d ptLeftFace6 = ptLeftFace1- bDepth*x0;ptLeftFace6.vis(4); 
		Point3d ptLeftFace7 = ptLeftFace6 + U(10)*z0;ptLeftFace7.vis(3);
		Point3d ptLeftFace8 = ptLeftFace7 + U(25)*x0 + U(25)*z0;ptLeftFace8.vis(3);
		Point3d ptLeftFace9 = ptLeftFace3 - plateTh*x0;ptLeftFace9.vis(4);
		Point3d ptLeftFace10 = ptLeftFace4 - plateTh*x0;ptLeftFace10.vis(4);
		Point3d ptLeftFace11 = ptLeftFace5 - U(10)*z0 ;ptLeftFace11.vis(4);
		Point3d ptLeftFace12 = ptLeftFace11 - U(5)*z0 + U(5)*x0;ptLeftFace12.vis(4);
		//  Draw the Base polyline from the points just created.
		PLine plLeftSide();
		plLeftSide.addVertex(ptLeftFace1);
		plLeftSide.addVertex(ptLeftFace2);
		plLeftSide.addVertex(ptLeftFace9);
		plLeftSide.addVertex(ptLeftFace3);
		plLeftSide.addVertex(ptLeftFace4);
		plLeftSide.addVertex(ptLeftFace10);
		plLeftSide.addVertex(ptLeftFace5);
		plLeftSide.addVertex(ptLeftFace11);
		plLeftSide.addVertex(ptLeftFace12);
		plLeftSide.addVertex(ptLeftFace8);
		plLeftSide.addVertex(ptLeftFace7);
		plLeftSide.addVertex(ptLeftFace6);plLeftSide.close();plLeftSide.vis(3);
		//  Create a Body from the polyline just created and createa Metal part from it.
		Body bdLeftSide (plLeftSide, plateTh*y0, 1);
		MetalPart(bdLeftSide);
		
		//  Create a copy of the Body you have just created
		Body bdRightSide = bdLeftSide;
		//  Move the copied body for the right hand face of the Hanger and createa Metal part from it.
		bdRightSide.transformBy(_W0*-y0 - plateTh*y0);
		MetalPart mpRightSide(bdRightSide);
		}
		
		else if (hType == 2)
		{
		// Create the Base for the metal part on the left face of Beam1
		Point3d ptLeftBase1 = ptLBot + U(15)*z0 + plateTh*y0;ptLeftBase1.vis(1);
		Point3d ptLeftBase2 = ptLeftBase1 - U(30)*x1 + U(30)*y1;ptLeftBase2.vis(1);
		Point3d ptLeftBase3 = ptLeftC2  + U(30)*x1 - U(30)*y1;ptLeftBase3.vis(1);
		PLine plLeftBase();
		plLeftBase.addVertex(ptLeftBase1);
		plLeftBase.addVertex(ptLeftBase2);
		plLeftBase.addVertex(ptLeftBase3);
		plLeftBase.addVertex(ptLeftC2);
		plLeftBase.addVertex(ptLeftC);plLeftBase.close();plLeftBase.vis(1);
		MetalPart (plLeftBase, plateTh*-x0,1);
		
		// Create the Base for the metal part on the left face of Beam1
		Point3d ptRightBase1 = ptRBot + U(15)*z0 - plateTh*y0;ptRightBase1.vis(1);
		Point3d ptRightBase2 = ptRightBase1 + U(30)*x1 + U(30)*y1;ptRightBase2.vis(1);
		Point3d ptRightBase3 = ptRightC2  - U(30)*x1 - U(30)*y1;ptRightBase3.vis(1);
		PLine plRightBase();
		plRightBase.addVertex(ptRightBase1);
		plRightBase.addVertex(ptRightBase2);
		plRightBase.addVertex(ptRightBase3);
		plRightBase.addVertex(ptRightC2);
		plRightBase.addVertex(ptRightC);plRightBase.close();plRightBase.vis(1);
		MetalPart (plRightBase, plateTh*-x0,1);		

		// Create the Face Points for the metal part on the left face of Beam0
		Point3d ptLeftFace1 = ptLBot - U(10)*x0;ptLeftFace1.vis(3);
		Point3d ptLeftFace2 = ptLeftFace1 + U(5)*z0;ptLeftFace2.vis(3);
		Point3d ptLeftFace3 = ptLeftFace2 + U(10)*x0 + U(10)*z0;ptLeftFace3.vis(3);
		Point3d ptLeftFace4 = ptLBot + cHeight*z0;ptLeftFace4.vis(3);
		Point3d ptLeftFace5 = ptLeftFace4 - U(35)*x0 - U(35)*z0;ptLeftFace5.vis(3);
		Point3d ptLeftFace6 = ptLeftFace1 - bDepth*x0;ptLeftFace6.vis(3); 
		Point3d ptLeftFace7 = ptLeftFace6 + U(10)*z0;ptLeftFace7.vis(3);
		Point3d ptLeftFace8 = ptLeftFace7 + U(25)*x0 + U(25)*z0;ptLeftFace8.vis(3);
		Point3d ptLeftFace9 = ptLeftFace3 - plateTh*x0;ptLeftFace9.vis(3);
		Point3d ptLeftFace10 = ptLeftFace4 - plateTh*x0;ptLeftFace10.vis(3);
		//Draw the polyline for the left face of Beam 0
		PLine plLeftSide();
		plLeftSide.addVertex(ptLeftFace1);
		plLeftSide.addVertex(ptLeftFace2);
		plLeftSide.addVertex(ptLeftFace9);
		plLeftSide.addVertex(ptLeftFace3);
		plLeftSide.addVertex(ptLeftFace4);
		plLeftSide.addVertex(ptLeftFace10);
		plLeftSide.addVertex(ptLeftFace5);
		plLeftSide.addVertex(ptLeftFace8);
		plLeftSide.addVertex(ptLeftFace7);
		plLeftSide.addVertex(ptLeftFace6);plLeftSide.close();plLeftSide.vis(3);
		//  Create a Body from the polyline just created and createa Metal part from it.
		Body bdLeftSide (plLeftSide, plateTh*y0, 1);
		MetalPart(bdLeftSide);

		//  Create a copy of the Body you have just created
		Body bdRightSide = bdLeftSide;
		//  Move the copied body for the right hand face of the Hanger and createa Metal Part from it.
		bdRightSide.transformBy(_W0*-y0 - plateTh*y0);
		MetalPart mpRightSide(bdRightSide);

		}

		// Create the points for the Matal Part under Beam 0
		Point3d ptBase1 = ptLBot - U(10)*x0 + plateTh*y0;ptBase1.vis(6);
		Point3d ptBase2 = ptBase1 - bDepth*x0;ptBase2.vis(6);
		Point3d ptBase3 = ptBase2 - _W0*y0 - plateTh*y0 - plateTh*y0;ptBase3.vis(6);
		Point3d ptBase4 = ptBase1 - _W0*y0 - plateTh*y0 - plateTh*y0;;ptBase4.vis(6);
		// Draw the polyline for  the Matal Part under Beam 0
		PLine plBase(ptBase1,ptBase2,ptBase3,ptBase4);plBase.close();plBase.vis(6);
		// Create the Matal Part under Beam 0
		MetalPart (plBase, plateTh*-z0,1);
}

else 
{ 
	reportWarning ("Can't Create This Connection Because \nThe Beams Are Too Small." );
}










#End
#BeginThumbnail


#End
