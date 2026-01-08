source "/home/chenlin1/miniconda3/etc/profile.d/conda.sh"
conda init
conda activate evolve
python openevolve-run.py\
    examples/function_minimization/initial_program.py\
    examples/function_minimization/evaluator.py\
    --config configs/local_vllm.yaml\
    --iterations 100
    --checkpoint examples/function_minimization/openevolve_output/checkpoints/checkpoint_100