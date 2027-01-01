"""Second batch and independent checks in one serial process."""
import sys
from bit import batch
from audit import main
if __name__=='__main__':
    batch(sys.argv[1])
    main(sys.argv[1])
