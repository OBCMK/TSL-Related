#Version 7
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/*
Modified by: (kr@hsb-cad.com)
date:(17/December/2008) 
version 1.7
comment: removed the T() method from the bm.name method arguments.

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(12/Feb/2007) 
version 1.5

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(15/Jan/2007) 
version 1.4

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(09/Jan/2007) 
version 1.3
comments :   Beam with Name Code "A" will be Very Top Plate;
                     Beam with Name Code "B" will be Top Plate;
                     Beam with Name Code "C" will be Bottom Plate;


Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(28/Dec/2006) 
version 1.2 
Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(26/Dec/2006) 
version 1.1 

Comments: Draw beams with T connection with Top Plate/Bottom Plate 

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
* Revised: Santiago Ramirz
* Change: First revision
*/

//KR:26-5-06: bugfix in coordinate system to draw symbol, and added text height depending on beamsize
//YH 3-Oct-06: add T() to translate

String arDir[]={T("Horizontal"),T("Vertical")};
PropString strDir(1,arDir,T("Direction"));
PropString strDim( 2, _DimStyles, T("Dimstyles"));
String arTB[]={T("Top Plate"),T("Bottom Plate")};
PropString strTB(0,arTB,T("Display"));

// symbols :  '/'  
//                   'O'   : letter O (not number zero)
//                   '\\'     need to have a double backslash
//                   'X'
//                   ' '      need blank (not empty otherwise TSL doesn't work)
//		      'T'  shows as symbol a T



String arHsbId[]={"-1","25","26","18","114","12","130","24","81","82","131","133","79","80","30","87","89","95","99","138","76","74","96","75","73","95","32","139","140", "60","61"};
char arCross[]={' ','X','X','X','X','/','/','X','/','/','X','X','T','T','X','X','X','\\','\\','X','X','/','\\','X','/','\\',' ','O','O', 'X','X'};


 if (strDir==arDir[1]) { // vertical
 	String arHsbIdVer[]={"32","4","83","78","12","86","94","71","114","3","5","114","57000","57010","57011","57012","57013","57014","7801","7802"};
	char arCrossVer[]={   'X',  'X',  'X',  'X',   '/',     'X',  'X'  ,'X',    ' ',     ' ',  ' ',    ' ',     'X',           ' ',           ' ',      ' ',             ' ',       ' ',           'X',     'X'};
	arHsbId=arHsbIdVer;
	arCross=arCrossVer;
 }


if (_bOnInsert) {
  Viewport vp = getViewport(T("Select the viewport from which the element is taken")); // select viewport
  _Viewport.append(vp);

  return;

}

setMarbleDiameter(U(1,"mm"));//set the diameter of the tsl indictor
Display dp(-1); // use color of entity for frame
dp.dimStyle( strDim);

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;
	
/////////////////////////

Element el = vp.element();

CoordSys csVp = _Viewport[0].coordSys();
CoordSys csEl = el.coordSys();
Vector3d vecElX = csEl.vecX();
Vector3d vecElZ = csEl.vecZ();
vecElX.transformBy(csVp);
vecElZ.transformBy(csVp);

Beam bmT[0];
Beam bmB[0];
 Beam arBeam[0]; 
 arBeam  = el.beam();
	
for (int i=0; i<arBeam.length(); i++) 
{
	String ss=arBeam[i].hsbId();
	String s=arBeam[i].name();

	int iHsbId = arHsbId.find(arBeam[i].name("hsbId"));	
	Beam bm;
	
	String sBmCode=arBeam[i].name("beamcode").token(0);
	sBmCode.makeUpper();
		//sBmCode==T("A")||
	if(  (sBmCode==T("B"))&&strTB==arTB[0])// top plate
	{
		bmT.append(arBeam[i]);
		bm=arBeam[i];
	}
	if(sBmCode==T("C")&&strTB==arTB[1])  //bottom plate
	{
		bmB.append(arBeam[i]);
		bm=arBeam[i];
	}

	double dHL = bm.dL()/2;
	if(dHL==0)
		continue;
	double dHH = bm.dH()/2;
	double dHW = bm.dW()/2;
	Point3d ptM = bm.ptCen();
	Point3d pta = bm.ptCen()+bm.vecX()*dHL+bm.vecY()*dHW+bm.vecZ()*dHH;
	Point3d ptb = bm.ptCen()-bm.vecX()*dHL-bm.vecY()*dHW-bm.vecZ()*dHH;

	Point3d ptc = bm.ptCen()+bm.vecX()*dHL-bm.vecY()*dHW+bm.vecZ()*dHH;
   	Point3d ptd = bm.ptCen()-bm.vecX()*dHL+bm.vecY()*dHW-bm.vecZ()*dHH;

	Vector3d vecBeamZ = bm.vecD(csEl.vecZ()) * bm.dD(csEl.vecZ());
	vecBeamZ.transformBy(csVp);
	double dTextHeight = 0.5*vecBeamZ.length();
	dp.textHeight(dTextHeight);
		
	ptM.transformBy(csVp);
	pta.transformBy(csVp);
	ptb.transformBy(csVp);
	//ptM.vis();
	//pta.vis();
	//ptb.vis();
		
	PLine L1(pta,ptb);
		
 	ptc.transformBy(csVp);
	ptd.transformBy(csVp);
	PLine L2(ptc,ptd);
	PLine L3( pta, ptc);
	PLine L4( ptb, ptd);
	PLine L5( L3.ptMid(), L4.ptMid());

	double dStr = dHW*.8;
	if (dHH<dHW){
		dStr = dHH*.8;
	}
	PLine Plcir; Plcir.createCircle(ptM,bm.vecX(),dStr);
	if(iHsbId<0)
	{
		iHsbId=0;
	}
	char Cross = arCross[iHsbId];
	Body bdBeam = bm.realBody();
	bdBeam.transformBy(csVp);
	dp.draw(bdBeam);
	
	String sText;
  	
	if (Cross=='X') 
	{
		dp.draw(L1);
		dp.draw(L2);
	}	   	

	if (Cross=='/') 
	{
		dp.draw(L1);
	}	   	
   	
	if (Cross=='\\')
	{
		dp.draw(L2);
	}	   	

	if (Cross=='O')
	{
		Plcir.transformBy(csVp);
		dp.draw(Plcir);
	}	   	

	if (Cross=='T')
	{
		sText = "T";
    	}	   	
			
	if ( sText != "")
	{
		//dp.draw( sText, ptM, bm.vecZ(), bm.vecY(),0,0, _kDevice);
		dp.draw( sText, ptM, vecElX, vecElZ ,0,0, _kDevice);
	}
}

for (int i=0; i<arBeam.length(); i++)
{
	// loop over list items
    	int bOK = false;
    	int ndraw=0;
	Beam bm= arBeam[i];
  
   	int iHsbId = arHsbId.find(bm.name("hsbId"));	
   	String s=bm.name();
	String ss=bm.hsbId();
    	
	String sBmCode=arBeam[i].name("beamcode").token(0);
	sBmCode.makeUpper();
		
	//top beam
 	if(strTB==arTB[0] )
      {
		for(int t=0;t<bmT.length();t++)
		{
			if(sBmCode==T("C"))
				continue;
			int nTop=bm.hasTConnection(bmT[t],U(200),1);
			if(nTop==1)
				ndraw=1;
		}
	}
	//bottom beam
	if(strTB==arTB[1] )
      {
		for(int b=0;b<bmB.length();b++)
		{
			if((sBmCode==T("A")||sBmCode==T("B")))
				continue;
			int nBot=bm.hasTConnection(bmB[b],U(1),0);
			if(nBot==1)
				ndraw=1;
		}
	}
	
	if(ndraw==1)
	{
		double dHL = bm.dL()/2;
		double dHH = bm.dH()/2;
		double dHW = bm.dW()/2;

    		Point3d ptM = bm.ptCen();
   		Point3d pta = bm.ptCen()+bm.vecX()*dHL+bm.vecY()*dHW+bm.vecZ()*dHH;
   		Point3d ptb = bm.ptCen()-bm.vecX()*dHL-bm.vecY()*dHW-bm.vecZ()*dHH;

   		Point3d ptc = bm.ptCen()+bm.vecX()*dHL-bm.vecY()*dHW+bm.vecZ()*dHH;
   		Point3d ptd = bm.ptCen()-bm.vecX()*dHL+bm.vecY()*dHW-bm.vecZ()*dHH;

		Vector3d vecBeamZ = bm.vecD(csEl.vecZ()) * bm.dD(csEl.vecZ());
		vecBeamZ.transformBy(csVp);
		double dTextHeight = 0.5*vecBeamZ.length();
		dp.textHeight(dTextHeight);
		
		ptM.transformBy(csVp);
		pta.transformBy(csVp);
		ptb.transformBy(csVp);
		ptM.vis();
		pta.vis();
		ptb.vis();
		
		PLine L1(pta,ptb);
		
 		ptc.transformBy(csVp);
		ptd.transformBy(csVp);
		PLine L2(ptc,ptd);

		PLine L3( pta, ptc);
		PLine L4( ptb, ptd);
		PLine L5( L3.ptMid(), L4.ptMid());

		double dStr = dHW*.8;
		if (dHH<dHW){
			dStr = dHH*.8;
		}
		PLine Plcir; Plcir.createCircle(ptM,bm.vecX(),dStr);
		if(iHsbId<0)
		{
			iHsbId=0;
		}
		char Cross = arCross[iHsbId];
		if(ss=="214")
		{
			Cross='/';
		}
		
		if(ss=="66")
		{
			Cross='/';
		}
		if(ss=="67")
		{
			Cross='/';
		}

		if(ss=="68")
		{
			Cross='/';
		}

		if(ss=="69")
		{
			Cross='/';
		}

		Body bdBeam = bm.realBody();
		bdBeam.transformBy(csVp);
		dp.draw(bdBeam);
		
		String sText;
   	
    		if (Cross=='X') 
		{
			dp.draw(L1);
			dp.draw(L2);
    		}	   	

    		if (Cross=='/') 
		{
			dp.draw(L1);
    		}	   	
   	
    		if (Cross=='\\')
		{
			dp.draw(L2);
    		}	   	

    		if (Cross=='O')
		{
			Plcir.transformBy(csVp);
			dp.draw(Plcir);
    		}	   	

    		if (Cross=='T')
		{
			sText = "T";
    		}	   	
			
		if ( sText != "")
		{
			//dp.draw( sText, ptM, bm.vecZ(), bm.vecY(),0,0, _kDevice);
			dp.draw( sText, ptM, vecElX, vecElZ ,0,0, _kDevice);
		}
	}  
}





#End
#BeginThumbnail






#End
