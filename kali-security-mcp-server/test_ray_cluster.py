import ray
import numpy as np
import time

ray.init(address="192.168.100.2:7399")

@ray.remote
def compute_heavy_task(size=1000000):
    # Create large array to test data transfer
    data = np.random.rand(size)
    result = np.sum(data ** 2)
    return result

# Submit tasks to both nodes
start_time = time.time()
futures = [compute_heavy_task.remote() for _ in range(8)]
results = ray.get(futures)
end_time = time.time()

print(f"Completed 8 tasks in {end_time - start_time:.2f} seconds")
print(f"Results: {results[:3]}...")  # Show first 3 results
print(f"Cluster status:")
ray.status()
