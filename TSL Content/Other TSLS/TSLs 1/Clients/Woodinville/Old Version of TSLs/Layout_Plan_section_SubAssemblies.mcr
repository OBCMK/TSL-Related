#Version 7
#BeginDescription
mk31-8-04: Only showing timbers known to be set as subassemblies
mk:25-8-04: Only showing timbers known to be set as modules
Shows Letters on each stud in plan view.




















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
String arDir[]={"Horizontal","Vertical"};
PropString strDir(1,arDir,"Direction");


// symbols :  '/'  
//                   'O'   : letter O (not number zero)
//                   '\\'     need to have a double backslash
//                   'X'
//                   ' '      need blank (not empty otherwise TSL doesn't work)


//this is for the horizontal plan. type qq and select timber to find id
String arHsbId[]={"18","12","32","73","74","75","76","95","96","99","24","30"  ,"79"   ,"81"  ,"80"  ,"82","131" ,"133","130","138"};
char arCross[]={'S'       ,'B'   , ' '   ,'T'   ,'T'   ,'S'   ,'S'    ,'C'  ,'C' , 'C'    ,'S'  ,'S'    ,'T'     ,'S'     ,'T'     ,'S'     ,'S'    ,'S'     ,'T'       ,'S'};

//this for the vertical plan. type qq and select timber to find id
 if (strDir==arDir[1]) { // vertical
 	String arHsbIdVer[]={};
	char arCrossVer[]={};
	arHsbId=arHsbIdVer;
	arCross=arCrossVer;
 }


if (_bOnInsert) {
  Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
  _Viewport.append(vp);

  return;

}



Display dp(-1); // use color red
dp.dimStyle("HSB-VP"); // dimstyle was adjusted for display in paper space, sets textHeight


// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;
	
/////////////////////////

Element el = vp.element();

CoordSys csVp = _Viewport[0].coordSys();



  Beam arBeam[0]; 
  arBeam  = el.beam();

for (int i=0; i<arBeam.length(); i++) {
    // loop over list items
    int bOK = false;
    Beam bm = arBeam[i];


    int iHsbId = arHsbId.find(bm.name("hsbId"));	

	if (iHsbId>-1){

		double dHL = bm.dL()/2;
		double dHH = bm.dH()/2;
		double dHW = bm.dW()/2;

    		Point3d ptM = bm.ptCen();
   		Point3d pta = bm.ptCen()+bm.vecX()*dHL+bm.vecY()*dHW+bm.vecZ()*dHH;
   		Point3d ptb = bm.ptCen()-bm.vecX()*dHL-bm.vecY()*dHW-bm.vecZ()*dHH;

   		Point3d ptc = bm.ptCen()+bm.vecX()*dHL-bm.vecY()*dHW+bm.vecZ()*dHH;
   		Point3d ptd = bm.ptCen()-bm.vecX()*dHL+bm.vecY()*dHW-bm.vecZ()*dHH;

		
ptM.transformBy(csVp);
pta.transformBy(csVp);
		ptb.transformBy(csVp);
		PLine L1(pta,ptb);

 		ptc.transformBy(csVp);
		ptd.transformBy(csVp);
		PLine L2(ptc,ptd);

		double dStr = dHW*.8;
		if (dHH<dHW){
			dStr = dHH*.8;
		}
		PLine Plcir; Plcir.createCircle(ptM,bm.vecX(),dStr);

    int iHsbId = arHsbId.find(bm.name("hsbId"));	
//	String strModule = bm.name("Module");

	//if ( (iHsbId>-1) && (strModule > "")){

TslInst subAss = bm.subAssembly();
if ( (iHsbId>-1) && (subAss.bIsValid())){


		Body bdBeam = bm.realBody();
		bdBeam.transformBy(csVp);
		dp.draw(bdBeam);

 
}
	

    		char Cross = arCross[iHsbId];
   	
    		if (Cross=='S')
if ( (iHsbId>-1) && (subAss.bIsValid())){
 {
			dp.draw(L1);
			dp.draw(L2);

String str1 = "S";



dp.draw(str1,ptM,_XW,_YW,0,0); // draw a string with center point at pnt2

 		}}


    		if (Cross=='B') 

if ( (iHsbId>-1) && (subAss.bIsValid())){{
		

String str2 = "B";
dp.draw(str2,ptM,_XW,_YW,0,0); // draw a string with center point at pnt2

    		}	}  



	if (Cross=='C')

if ( (iHsbId>-1) && (subAss.bIsValid())){ {
		

String str3 = "C";
dp.draw(str3,ptM,_XW,_YW,0,0); // draw a string with center point at pnt2

    		}	}  





    		if (Cross=='T') 
if ( (iHsbId>-1) && (subAss.bIsValid())){{
		
			dp.draw(L2);
String str4 = "J";
dp.draw(str4,ptM,_XW,_YW,0,0); // draw a string with center point at pnt2

    		}	  }



	   	




















    		if (Cross=='/') {
			

String str8 = "z";
dp.draw(str8,ptM,_XW,_YW,0,0); // draw a string with center point at pnt2dp.draw(L1);
    		}	   	

   	
    		if (Cross=='\\') {
			dp.draw(L2);
    		}	   	


    		if (Cross=='O') {
			Plcir.transformBy(csVp);
			dp.draw(Plcir);
    		}	   	



	}
}














#End
#BeginThumbnail

#End
