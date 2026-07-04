DefineConstant[ AIR=1, RING=2, OUTER=3, SIGMA=5.8e+07, FREQ=2.998e+07, B0=1.0 ];
Group { Air=Region[AIR]; Ring=Region[RING]; Outer=Region[OUTER];
  Vol=Region[{Air,Ring}]; Vol_C=Region[{Ring}]; }
Function { mu0=4*Pi*1e-7; nu[]=1.0/mu0; sigma[Ring]=SIGMA; }
Jacobian { {Name Jac; Case{ {Region All; Jacobian Vol;} }} }
Integration { {Name I1; Case{ {Type Gauss; Case{ {GeoElement Triangle; NumberOfPoints 4;} }} }} }
Constraint { {Name aext; Case{ {Region Outer; Value -B0*X[];} }} }
FunctionSpace { {Name Ha; Type Form0;
  BasisFunction{ {Name sn; NameOfCoef an; Function BF_Node; Support Vol; Entity NodesOf[All];} }
  Constraint{ {NameOfCoef an; EntityType NodesOf; NameOfConstraint aext;} } } }
Formulation { {Name MagDyn; Type FemEquation;
  Quantity{ {Name a; Type Local; NameOfSpace Ha;} }
  Equation{
    Galerkin{ [ nu[]*Dof{Grad a}, {Grad a} ]; In Vol; Jacobian Jac; Integration I1; }
    Galerkin{ DtDof[ sigma[]*Dof{a}, {a} ]; In Vol_C; Jacobian Jac; Integration I1; } } } }
Resolution { {Name Eddy; System{ {Name S; NameOfFormulation MagDyn; Type Complex; Frequency FREQ;} }
  Operation{ Generate[S]; Solve[S]; SaveSolution[S]; } } }
PostProcessing { {Name pp; NameOfFormulation MagDyn;
  Quantity{ {Name By; Value{ Term{ [ -CompX[{Grad a}] ]; In Vol; Jacobian Jac;} }} } } }
PostOperation { {Name out; NameOfPostProcessing pp;
  Operation{ Print[ By, OnPoint{0,0,0}, Format SimpleTable, File "slot_by.txt" ]; } } }
