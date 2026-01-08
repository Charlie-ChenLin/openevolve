# from examples.circle_packing.openevolve_output.best.best_program import run_packing, visualize
from examples.circle_packing.openevolve_output.checkpoints.checkpoint_470.openevolve_output.best.best_program import run_packing, visualize

centers, radii, sum_radii = run_packing()
print(f"Sum of radii: {sum_radii}")
visualize(centers, radii)
# /mnt/shared-storage-user/chenlin1/openevolve/examples/circle_packing/openevolve_output/checkpoints/checkpoint_470/openevolve_output/best/best_program.py