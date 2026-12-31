"""Compile locally in a fresh directory. Std mode needs only the pinned Lean installation."""
import argparse, os, re, subprocess, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

here = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--std', action='store_true', help='check the eight core examples without Mathlib')
parser.add_argument('--record', action='store_true', help='replace the public audit transcript')
parser.add_argument('--jobs', type=int, default=1, help='maximum number of concurrent Lean processes')
args = parser.parse_args()
if args.jobs < 1:
    parser.error('--jobs must be positive')
if args.std and args.record:
    parser.error('Use --record only on a full pass')
modules = ['Iteration','Odd','Paths','Newton','Recovery','PowerSupport']
if args.std:
    modules += ['CapIntervals','CapWindow']
else:
    modules += ['Even','Probes','Minor','Scale','Assemble','Outside','LastTerm','Small','Difference','Filters','Levels','Symmetry','Grid','Surgery','Power','PowerSums','Block','FiniteTests','Support','Refined','Escape','Quota','Spaced','BoundGrid','ProbeGrid','Channel','Infection','Cut','Moment', 'Height', 'Unipotent', 'Winding', 'Lifting', 'FirstOrder', 'Twelve', 'Plat', 'WhiteheadGap', 'DoubleWhitehead', 'SparseRows', 'SlopeCost', 'Hyperplane', 'AffinePeriods', 'Variations', 'GermPair', 'Signs', 'JointLift', 'Galois', 'Multiplicity', 'Balanced', 'Columns', 'GapRoots', 'JetGrowth', 'RootSupport', 'Energy', 'LeadingJet', 'EulerGcd', 'MomentScale', 'RootTrace', 'TrefoilResidue', 'StageVal', 'BandOrder', 'FrobeniusJet', 'TorsionDigits', 'GridInterpolation', 'TraceWeight', 'RelationKernel', 'PowerDensity', 'LogPivots', 'ClaspChoice', 'PrimeBasis', 'OddMoments', 'SurgeryGram', 'WhiteheadFactor', 'WhiteheadVariance', 'GrowthRecord', 'TraceTransport', 'LayerIntersection', 'TransportRank', 'JetIdempotent', 'PhaseMatrix', 'CubicPhase', 'OddOrbit', 'DensityJet', 'PhaseSeparation', 'ConjugateJet', 'SlowMode', 'DivisorBudget', 'SpectralStep', 'PrimeChannels', 'Period', 'SmallPeriod', 'VolumeOrder', 'DyadicTrace', 'DyadicLayer', 'TripleTwist', 'TraceForm', 'CableArrow', 'DotConnection', 'CableBalance', 'SymmetricStep','InvariantRows', 'NewtonLocal', 'ExceptionalRows', 'NewtonSequence', 'NewtonSlope', 'SpectralLevel', 'LeePencil', 'BarExcess', 'CableCenter', 'LeeLevel', 'CapTransfer', 'CapSigns', 'CapCost', 'CapBlock', 'CapIntervals', 'CapWindow', 'CapSubstitution', 'CapCoupling', 'CapInvolution', 'CapDotted', 'CapLevel', 'CapBarTensor', 'OrbitPeriod', 'OrbitSupport', 'OrbitDouble', 'CapIntegral', 'ValuedLevel', 'OrbitTate', 'OrbitDigit', 'OrbitDrop', 'OrbitRecovery', 'OrbitPhase', 'OrbitSpacing', 'OrbitIntegral', 'CapLeading', 'CapDelay', 'SwapCollar', 'SwapSecondary', 'SwapOdd', 'SignedCollar', 'SwapGauge', 'SeamTransport', 'SwapJet', 'FormalDouble', 'SwapResidue', 'SwapLoss', 'TowerEscape', 'DiagonalCapacity', 'FloerSpacing', 'ForkDegrees', 'ForkSquare', 'ForkObstruction', 'RankComparison', 'SquareTransfer', 'IslandTrace', 'ReflectionParity', 'MinusCost', 'DiagonalLength', 'WeightedWindow', 'SlopeBudget', 'IdealFactor', 'MirrorLine', 'HiddenFloor', 'QuantumCuts', 'Windows', 'ShiftCube', 'WeightLift', 'ColourSupport', 'ColourEdge', 'HeightMinors', 'BarCost', 'ActionCut', 'StableScalar', 'LineProduct', 'AbsoluteOrigin', 'PathPole', 'AxisWindow', 'TwoStrings', 'EndpointCuts', 'FreeShift', 'CentralPath', 'SupportGap', 'DistantPair', 'FarPair', 'OddSquare', 'ForkPair', 'FivePairs', 'OpposedCuts', 'RowPotential', 'OddExtension', 'TileVariation', 'ParitySlopes', 'OddLengths', 'TrefoilParity', 'HeightMoment', 'PointCharge', 'SplitHeight', 'PlaneKoszul', 'CyclicTorsion', 'BarPairing', 'LayerGrowth', 'PrefixTensor', 'SumParity', 'DoubleRank', 'HatRate', 'BranchRate', 'BarcodeRank', 'TwistRank', 'TwoDisks', 'SeamTwist', 'SphericalKernel', 'ArcSlope', 'CoverDeficit', 'RimPath', 'CrossingGauge', 'PairLog', 'ProbeIdeal', 'ProbeLift', 'PlatTransport', 'PlatAlternant', 'CutRigidity', 'CutTransport', 'Prism', 'GridExchange', 'ReturnPath', 'SignatureShift','FourClosures','GenusTwo', 'CenterPass', 'PairRecovery', 'HalfTurn', 'DiskSeparation', 'PairedLift', 'BallPaths', 'FibonacciCut', 'FibonacciFiber', 'FibonacciLift', 'CyclicFold', 'PartialBar', 'CartanLine', 'PowerRecovery', 'CuspReturn', 'TwoCups', 'EscapeCone', 'JetPowers', 'CubicFilter', 'CubicTangent', 'MirrorReturn', 'CrossingRows', 'RotorFilling', 'RotorTrees', 'RotorLinking', 'ReversePair', 'CubeDistance', 'MixedFaces', 'SignedCuts', 'PlaneSwitch', 'OddIndex', 'OppositeShears', 'AscendingSquare', 'ThomCube', 'TreeTransport', 'ShadowWidth', 'PlaneDefect', 'CutExtension', 'ActivityBlocks', 'TreeAlgebra', 'JonesTangent', 'BoundaryComplex', 'FaceWeights', 'TreeLattices', 'FourthTransfer', 'OddComparison', 'FreeCorner', 'PlaneRigidity', 'FourthSquare', 'ArcPotential', 'EllipticCube', 'EllipticLift', 'EllipticCusp', 'EllipticTate', 'NodalInvariant', 'NodalLattice', 'NodalSmoothing', 'NodalMoment', 'NodalFiltration', 'AdditiveCurve', 'PartitionEdge', 'HeatConnection', 'HeatResidue', 'IntegralHeat', 'BinarySpectrum', 'TranslatedTrees', 'PlumbingTrees', 'TreeSeries', 'ImageReduction', 'ColorTransport', 'ColorSplitting', 'FayCurve', 'BinaryFay', 'TreeSymmetry', 'TreeKoszul', 'OddDerivative', 'ResidueWidth', 'PlaneLift', 'SignedPeriod']
    assert {p.stem for p in here.glob('*.lean')} == set(modules), 'Register new sources here'
log = []
version = subprocess.check_output(['lean','--version'],cwd=here,text=True)
pin = (here/'lean-toolchain').read_text().strip().split(':v')[-1]
if f'version {pin},' not in version:
    raise SystemExit('Expected Lean '+pin)
log.append('Lean '+pin+'    warnings as errors    fresh local oleans')
with tempfile.TemporaryDirectory(prefix='jones-') as dest:
    env = dict(os.environ)
    env['LEAN_PATH'] = os.pathsep.join(filter(None,[dest, env.get('LEAN_PATH')]))
    def compile_one(name, deps):
        for dep in deps:
            dep.result()
        file = here / (name+'.lean')
        raw = file.read_text()
        if re.search(r'\b(?:axiom|sorry|admit|native_decide|unsafe)\b', raw):
            raise SystemExit('Review trust boundary in '+name)
        out = subprocess.run(['lean','-DwarningAsError=true','-o',str(Path(dest)/(name+'.olean')),
                       file.name],cwd=here,env=env,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        if out.returncode:
            raise SystemExit(out.stdout)
        deps = re.findall(r"depends on axioms:\s*\[([^]]*)\]",out.stdout)
        no_deps = re.findall(r"^'[^'\n]+' does not depend on any axioms$",out.stdout,re.M)
        reports = len(deps) + len(no_deps)
        if reports != raw.count('#print axioms') or not reports:
            raise SystemExit('Missing axiom reports in '+name+'\n'+out.stdout)
        for dep in deps:
            if set(re.split(r',\s*',dep.strip()))-{'propext','Classical.choice','Quot.sound'}:
                raise SystemExit('Unexpected dependency in '+name+'\n'+out.stdout)
        return reports, '\n'+file.name+'\n'+out.stdout.strip()

    # Submit in topological order. Each process reads completed local imports
    # from the fresh build, and transcripts always follow registration order.
    pending = {}
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        for name in modules:
            raw = (here / (name+'.lean')).read_text()
            names = re.findall(r'^import\s+(\w+)', raw, re.M)
            deps = [pending[n] for n in names if n in modules]
            pending[name] = pool.submit(compile_one, name, deps)
        for name, future in pending.items():
            reports, transcript = future.result()
            print(f'{name:14}  {reports:2} axiom reports',flush=True)
            log.append(transcript)
record = '\n'.join(log)+'\n'
if args.record:
    (here/'audit.txt').write_text(record)
elif not args.std and (here/'audit.txt').read_text() != record:
    raise SystemExit('Axiom transcript has changed. Review the changes before using --record.')
print(f'{len(modules)} files passed. The geometric inputs remain separate proof obligations.')
