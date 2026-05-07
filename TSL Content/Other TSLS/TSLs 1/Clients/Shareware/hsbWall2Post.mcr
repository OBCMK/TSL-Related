#Version 7
#BeginDescription
Version 1.0   13.06.2006   th@hsbCAD.de
   - converts a ADT wall into a hsbCAD Post
   - usage: conversion of external ADT drawings into hsbCAD entities
   - ADT wall will be deleted after conversion (optional)
   - alignment of post will be done along the start and the endpoint of the wall
   - restrictions:
         - wall style must show body
         - wall must be left or right aligned
   - post will be attached to same group
      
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
	String sArNY[] = { T("No"), T("Yes")};

	PropString sMat(1,"",T("Material"));
	PropString sLab(2,"",T("Label"));	
	PropString sSubLab(3,"",T("Sublabel"));	
	PropString sName(4,T("Post"),T("Name"));

	PropInt nColor (0,5,T("Color"));
	PropString sDelete(5,sArNY,T("Delete Origin"));	

	
	
// on insert
	if (_bOnInsert){
		showDialogOnce();
		PrEntity ssE("\n" + T("Select a set of walls"),Wall());
		
		while (ssE.go()) 
		{	
			Entity ents[] = ssE.set();
			if (ents.length()==0) break;	
			
			// loop every wall
			for (int i = 0; i < ents.length(); i++)
			{
				Wall wall;
				wall = (Wall)ents[i];
				
					
				Vector3d vx, vy, vz;
				vx = wall.ptEnd() - wall.ptStart();
				vx.normalize();
				vz = _ZW;
				vy = vz.crossProduct(vx);
				
				
				
			// get dimensions
				Body bd = wall.realBody();	
				Point3d ptExtrL[0],ptExtrH[0],ptExtrW[0];
				ptExtrL = bd.extremeVertices(vz);
				ptExtrW = bd.extremeVertices(vx);
				ptExtrH = bd.extremeVertices(vy);
				
												
				if (ptExtrL.length() >0 && ptExtrW.length() >0 && ptExtrH.length() >0)
				{
					double dLength = vz.dotProduct(ptExtrL[1] - ptExtrL[0]);
					double dWidth	= vx.dotProduct(ptExtrW[1] - ptExtrW[0]);
					double dHeight	= vy.dotProduct(ptExtrH[1] - ptExtrH[0]);					
					
					// double check valid dimensions
					if (dLength >0 && dWidth >0 && dHeight >0)
					{
						Beam bm;
						bm.dbCreate(wall.ptStart(), vz, vx, vy, dLength, dWidth, dHeight, 1,1,-1);
						bm.setName(sName);
						bm.setMaterial(sMat);
						bm.setLabel(sLab);
						bm.setSubLabel(sSubLab);	
						bm.setColor(nColor);
						
						// assign to same group
						bm.assignToGroups(wall);
						
						// delete the source entity
						if (sDelete == sArNY[1])
							wall.dbErase();
						
					}// valid dimensions
				}// points found
			}//next i	
			
			
		}// do while
		eraseInstance();
		return;
	}// end on insert
	
#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`%[`.0#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"Q4@%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`"$`C!H`3YDZ98?7D?X_C^M`#E8,,BD`M`!
M0`4`%`$+VXW;XCL;]*?J,89)5.#"21W7I2Y4.Y8IDA0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#2H)ST/J.O^?TH`-Q7[W(_O?X_Y_*@
M!X((R.12`*`"@`H`*`*NV6#[GSIZ>G^?\BK`ECF23[IY]#UI`24@"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&[<'*?*?T/X?Y-`"A^<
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
1!0`4`%`!0`4`%`!0`4``_]D%
`

#End
