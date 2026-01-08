# Phase 1: Initial exploration
# python openevolve-run.py examples/circle_packing/initial_program.py \
#   examples/circle_packing/evaluator.py \
#   --config examples/circle_packing/config_phase_1.yaml \
#   --iterations 500
# sleep 2
Phase 2: Breaking through the plateau
python openevolve-run.py examples/circle_packing/openevolve_output/checkpoints/checkpoint_470/best_program.py \
  examples/circle_packing/evaluator.py \
  --config examples/circle_packing/config_phase_2.yaml \
  --iterations 5000
  # --iterations 500

# tmux: circl-packing