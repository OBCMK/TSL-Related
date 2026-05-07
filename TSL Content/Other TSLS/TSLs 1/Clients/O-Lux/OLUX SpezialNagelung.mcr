#Version 7
#BeginDescription
Version 1.0   31.08.2005   th@hsbCAD.de
   - erzeugt Nagelreihen, filtert Bauteile in bis zu drei Zonen und mit bis zu zwei verschiedenen
     Materialien je Zone
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");

 	int nArZone[]={-5,-4,-3,-2,-1,1,2,3,4,5};
	String sArNY[] = {T("No"), T("Yes")};

  	PropInt nZoneA(0,nArZone,T("Zone") + " A",5);
  	PropString sMatA0(0,"",T("Material") + " 1 A",5);
  	PropDouble dDistA0(0,U(68),T("Nailing distance")+ " 1 A");
  	PropString sMatA1(1,"",T("Material") + " 2 A",5);
  	PropDouble dDistA1(1,U(250),T("Nailing distance")+ " 2 A");

  	PropInt nZoneB(1,nArZone,T("Zone") + " B",5);
  	PropString sMatB0(2,"",T("Material") + " 1 B",5);
  	PropDouble dDistB0(2,U(68),T("Nailing distance")+ " 1 B");
  	PropString sMatB1(3,"",T("Material") + " 1 B",5);
  	PropDouble dDistB1(3,U(0),T("Nailing distance")+ " 2 B");

  	PropInt nZoneC(2,nArZone,T("Zone") + " C",5);
  	PropString sMatC0(4,"",T("Material") + " 1 C",5);
  	PropDouble dDistC0(4,U(0),T("Nailing distance")+ " 1 C");
  	PropString sMatC1(5,"",T("Material") + " 2 C",5);
  	PropDouble dDistC1(5,U(0),T("Nailing distance")+ " 2 C");

	//PropString sCreateNoNail(7,sArNY,T("create Nonail Area"));

	PropInt nToolIndex(4,11,T("Tooling index"));
	PropDouble dShrinkDistBeam(6,U(17), T("Distance to Edge") + " " + T("Beam"));	
	PropDouble dShrinkDistSheet(7,U(17), T("Distance to Edge") + " " + T("Sheet"));		
	PropDouble dShrinkDistNailLine(8,U(10), T("Distance to Edge") + " " + T("Nailingline"));	

	PropString sDimStyle(6,_DimStyles,T("Dimstyle"));
	PropInt nColor (3,171,T("Color"));
	
// bOnInsert
	if (_bOnInsert) {


  		// request the user for input properties
  		showDialog();

		int nZone[] = {nZoneA,nZoneA,nZoneB,nZoneB,nZoneC,nZoneC};
		String sMat[] = {sMatA0, sMatA1,sMatB0, sMatB1, sMatC0, sMatC1}; 
		double dDist[] = {dDistA0, dDistA1,dDistB0, dDistB1,dDistC0, dDistC1};
		int nNailColor[] = {94,154,1,3,5,6};
		
		
		//get roofelement
		Element el[0], elAll[0];
		PrEntity ssEl("Select element", Element());
  		if (ssEl.go())
    		elAll = ssEl.elementSet();
	
		for (int i = 0; i < elAll.length(); i++)
			//if (elAll[i].typeDxfName() == "HSBCADDBELEMENT")
				el.append(elAll[i]);
			



		// loop over elements
		for (int e = 0; e < el.length(); e++){
  			Beam beams[] = NailLine().removeGenBeamsWithNoNailingBeamCode(el[e].beam());			
			for (int i = 0; i< nZone.length(); i++){
				if (dDist[i]>0) {
					Sheet sh[] = el[e].sheet(nZone[i]);
					Sheet sheets[0];
					for (int s = 0; s < sh.length(); s++){
						if (sh[s].material() == sMat[i])
							sheets.append(sh[s]);
					}

						
					// remove all nailing lines of nZone with color nColorIndex
					NailLine nlOld[] = el[e].nailLine(nZone[i]);
					for (int n=0; n<nlOld.length(); n++) {
					NailLine nl = nlOld[n];
					if (nl.color()==nNailColor[i]) nl.dbErase();
					}
	
					int nSide = 1;
					if (nZone[i]<0) nSide = -1;
	
					// get coordSys of the back of zone 1 or -1, the surface of the beams
					CoordSys csBeam = el[e].zone(nSide).coordSys();
	
					// get the coordSys of the back of the zone to nail
					CoordSys csSheet = el[e].zone(nZone[i]).coordSys();
					Plane planeBeam(csBeam.ptOrg(),csBeam.vecZ());

					Plane planeSheet(csSheet.ptOrg(),csSheet.vecZ());
					double dTolDistPlaneBeam = U(3);
					double dTolDistPlaneSheet = U(3);
					int bAllowSheetsToMerge = TRUE;

	
					// calculate the nailing lines
					LineSeg arSeg[] = NailLine().calculateAllowedNailLineSegments(
						beams, planeBeam, dTolDistPlaneBeam, dShrinkDistBeam,
						sheets, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
						bAllowSheetsToMerge, dShrinkDistNailLine );
	
					// now add nailing lines
					for (int n=0; n<arSeg.length(); n++) {
					Point3d ptStart = arSeg[n].ptStart();
					Point3d ptEnd = arSeg[n].ptEnd();
	
					// make ElemNail tool to be used in the construction of a nailing line
					ElemNail enl(nZone[i], ptStart, ptEnd, dDist[i], nToolIndex);
	
					// add the nailing line to the database
					NailLine nl; nl.dbCreate(el[e], enl);
					nl.setColor(nNailColor[i]); // set color of Nailing line
					}
				}// end if dist>0
			}// next zone for
		}//nex e
  	eraseInstance(); // this TSL will not be added to the Acad database
  	return;
	}




#End
#BeginThumbnail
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
I\^"@`H`*`-3P[_R&;;_@7_H)KR\Z_P!RG\OS1[&0?\C"G\__`$EG_]D`
`

#End
